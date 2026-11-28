;;;; vs-stockfish.lisp -- one difficulty level against Stockfish held to a
;;;; set rating, to put the levels on an outside scale.
;;;;
;;;;   sbcl --script engine/tests/vs-stockfish.lisp LEVEL ELO STOCKFISH OUT [BLOCKS] [OPENINGS]
;;;;
;;;; LEVEL plays exactly as it does in a game on this machine: its own depth,
;;;; time, features and choice of move. Stockfish plays with UCI_LimitStrength
;;;; at UCI_Elo ELO, one thread, on a clock of 120 s + 1 s a move, the time
;;;; control its rating was calibrated at (anchored to CCRL 40/4). Each block
;;;; is OPENINGS openings (default 12) played twice with colours swapped.
;;;; After a block the rating moves toward where the level scores about half,
;;;; and at most BLOCKS blocks (default 3) are played. One JSON line per game
;;;; and one per block go to OUT.
;;;;
;;;; A measurement, not a test, and not part of the recorded results.

(require :asdf)
(asdf:load-asd (merge-pathnames "../symchess.asd" *load-truename*))
(asdf:load-system "symchess")

(in-package :symchess)

(defparameter *arguments*
  (let ((tail (member-if (lambda (a) (search "vs-stockfish" a)) sb-ext:*posix-argv*)))
    (if tail (rest tail) (rest sb-ext:*posix-argv*))))

(defparameter *sf-base-ms* 120000)
(defparameter *sf-increment-ms* 1000)

(defun sf-start (path elo)
  (let ((process (sb-ext:run-program path '() :input :stream :output :stream
                                               :error nil :wait nil)))
    (sf-send process "uci")
    (sf-wait process "uciok")
    (sf-send process "setoption name Threads value 1")
    (sf-send process "setoption name Hash value 16")
    ;; ELO 0: full strength, as a control.
    (when (plusp elo)
      (sf-send process "setoption name UCI_LimitStrength value true")
      (sf-send process (format nil "setoption name UCI_Elo value ~D" elo)))
    (sf-send process "isready")
    (sf-wait process "readyok")
    process))

(defun sf-send (process line)
  (let ((in (sb-ext:process-input process)))
    (write-line line in)
    (finish-output in)))

(defun sf-wait (process prefix)
  "Read lines until one starts with PREFIX; return it."
  (loop for line = (read-line (sb-ext:process-output process) nil nil)
        do (unless line (error "Stockfish closed its output"))
           (let ((line (string-right-trim '(#\Return) line)))
             (when (and (>= (length line) (length prefix))
                        (string= prefix line :end2 (length prefix)))
               (return line)))))

(defun sf-move (process moves white-ms black-ms)
  (sf-send process (format nil "position startpos~@[ moves~{ ~A~}~]" moves))
  (sf-send process (format nil "go wtime ~D btime ~D winc ~D binc ~D"
                           (max 1 white-ms) (max 1 black-ms) *sf-increment-ms* *sf-increment-ms*))
  (let ((line (sf-wait process "bestmove ")))
    (subseq line 9 (or (position #\Space line :start 9) (length line)))))

(defun level-move (p level)
  (tt-clear)
  (apply-level-features level)
  (unwind-protect
       (move-uci (choose-level-move
                  p
                  (search-position p :max-depth (level-depth level) :time-ms (level-time-ms level))
                  level))
    (set-engine-features)))

(defun play-one (sf level opening level-white)
  "One game. Returns (values result-for-level reason moves)."
  (sf-send sf "ucinewgame")
  (sf-send sf "isready")
  (sf-wait sf "readyok")
  (let* ((p (opening-position opening))
         (moves (copy-list opening))
         (sf-ms *sf-base-ms*)
         (sf-white (not level-white)))
    (loop
      (let ((outcome (game-outcome p)))
        (when outcome
          (return (values (cond ((eq outcome :draw) :draw)
                                ((eq (eq outcome :white) level-white) :win)
                                (t :loss))
                          (cond ((not (has-legal-move-p p)) (if (in-check-p p) "mate" "stalemate"))
                                ((> (pos-ply p) 240) "move limit")
                                (t "draw rule"))
                          moves))))
      (let* ((white-to-move (= (pos-side p) 1))
             (uci (if (eq white-to-move level-white)
                      (level-move p level)
                      (let* ((started (now-ms))
                             (m (sf-move sf moves
                                         (if sf-white sf-ms 60000)
                                         (if sf-white 60000 sf-ms))))
                        (setf sf-ms (+ (- sf-ms (- (now-ms) started)) *sf-increment-ms*))
                        m)))
             (m (parse-uci-move p uci)))
        (when (<= sf-ms 0)
          (return (values :win "Stockfish lost on time" moves)))
        (unless (and m (make-move p m))
          (error "Illegal move ~A after ~{~A ~}" uci moves))
        (setf moves (append moves (list uci)))))))

(defun json-line (out &rest pairs)
  (format out "{~{~A~^, ~}}~%"
          (loop for (k v) on pairs by #'cddr
                collect (format nil "~S: ~A" k
                                (typecase v
                                  (string (format nil "~S" v))
                                  (float (format nil "~,3F" v))
                                  (t v)))))
  (finish-output out))

(defun next-elo (elo fraction)
  (let ((step (cond ((>= fraction 0.75) 300) ((>= fraction 0.6) 150)
                    ((<= fraction 0.25) -300) ((<= fraction 0.4) -150) (t 0))))
    (if (zerop elo) 0 (max 1320 (min 3190 (+ elo step))))))

(destructuring-bind (level-name elo-text sf-path out-path &optional (blocks-text "3") (openings-text "12"))
    *arguments*
  (let* ((level (or (find-level level-name) (error "No level ~A" level-name)))
         (elo (parse-integer elo-text))
         (blocks (parse-integer blocks-text))
         (openings (subseq (append *match-openings* *more-openings*) 0 (parse-integer openings-text)))
         (played-at '()))
    (with-open-file (out out-path :direction :output :if-exists :append :if-does-not-exist :create)
      (dotimes (block blocks)
        (let ((sf (sf-start sf-path elo)) (wins 0) (draws 0) (losses 0))
          (push elo played-at)
          (unwind-protect
               (dolist (entry openings)
                 (dolist (level-white '(t nil))
                   (multiple-value-bind (result reason moves) (play-one sf level (rest entry) level-white)
                     (ecase result (:win (incf wins)) (:draw (incf draws)) (:loss (incf losses)))
                     (format t "~A" (ecase result (:win "+") (:draw "=") (:loss "-")))
                     (finish-output)
                     (json-line out "kind" "game" "level" level-name "elo" elo
                                    "opening" (first entry) "levelWhite" (if level-white "true" "false")
                                    "result" (string-downcase (symbol-name result)) "reason" reason
                                    "plies" (length moves)
                                    "moves" (format nil "~{~A~^ ~}" moves)))))
            (ignore-errors (sf-send sf "quit"))
            (ignore-errors (sb-ext:process-wait sf)))
          (let* ((games (+ wins draws losses))
                 (fraction (/ (+ wins (/ draws 2)) games)))
            (format t "~%~A against Stockfish ~D: ~D wins, ~D draws, ~D losses (~,1F%)~%"
                    level-name elo wins draws losses (* 100.0 fraction))
            (json-line out "kind" "block" "level" level-name "elo" elo
                           "wins" wins "draws" draws "losses" losses
                           "points" (float (* 100 fraction)))
            (let ((next (next-elo elo fraction)))
              ;; Done when it scores near half, or cannot go lower or higher.
              ;; At least two blocks where it scores near half; never back to a rating already played.
              (cond ((= next elo) (when (>= (length played-at) 2) (return)))
                    ((member next played-at) (return))
                    (t (setf elo next))))))))))
