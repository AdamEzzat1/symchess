;;;; run-tests.lisp -- engine test suite.   sbcl --script engine/tests/run-tests.lisp
;;;; Exits non-zero if any check fails.

(require :asdf)
(asdf:load-asd (merge-pathnames "../symchess.asd" *load-truename*))
(asdf:load-system "symchess")

(in-package :symchess)

(defvar *failures* 0)
(defvar *checks* 0)

(defmacro check (description form expected &key (test '#'equal))
  `(let ((actual ,form) (expected ,expected))
     (incf *checks*)
     (if (funcall ,test actual expected)
         (format t "  ok    ~A~%" ,description)
         (progn (incf *failures*)
                (format t "  FAIL  ~A~%        expected ~S~%        got      ~S~%"
                        ,description expected actual)))))

(defun section (name) (format t "~&~%== ~A~%" name))

(defun getf-string (plist key)
  "GETF for the string-keyed field lists the protocol layer builds."
  (loop for (k v) on plist by #'cddr
        when (equal k key) return v))

;;; ------------------------------------------------------------------ perft
;;; Reference counts: https://www.chessprogramming.org/Perft_Results

(defparameter *perft-suite*
  '(("startpos" "rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1"
     (20 400 8902 197281))
    ("kiwipete" "r3k2r/p1ppqpb1/bn2pnp1/3PN3/1p2P3/2N2Q1p/PPPBBPPP/R3K2R w KQkq - 0 1"
     (48 2039 97862))
    ("endgame ep/pins" "8/2p5/3p4/KP5r/1R3p1k/8/4P1P1/8 w - - 0 1"
     (14 191 2812 43238))
    ("promotions" "r3k2r/Pppp1ppp/1b3nbN/nP6/BBP1P3/q4N2/Pp1P2PP/R2Q1RK1 w kq - 0 1"
     (6 264 9467))
    ("castling/checks" "rnbq1k1r/pp1Pbppp/2p5/8/2B5/8/PPP1NnPP/RNBQK2R w KQ - 1 8"
     (44 1486 62379))))

(defun hash-consistent-p (p depth)
  "Incremental hash equals a from-scratch hash at every node to DEPTH."
  (and (= (pos-hash p) (compute-hash p))
       (or (zerop depth)
           (let* ((moves (make-move-array)) (n (generate-moves p moves)))
             (dotimes (i n t)
               (when (make-move p (aref moves i))
                 (let ((ok (hash-consistent-p p (1- depth))))
                   (unmake-move p)
                   (unless ok (return nil)))))))))

(section "perft")
(dolist (entry *perft-suite*)
  (destructuring-bind (name fen counts) entry
    (loop for expected in counts
          for depth from 1
          do (check (format nil "~A depth ~D" name depth)
                    (perft (pos-from-fen fen) depth) expected))))

(section "make/unmake and hashing")
(dolist (entry *perft-suite*)
  (destructuring-bind (name fen counts) entry
    (declare (ignore counts))
    (let* ((p (pos-from-fen fen)) (before (pos-to-fen p)))
      (check (format nil "~A incremental hash matches recomputed hash" name)
             (hash-consistent-p p 3) t)
      (check (format nil "~A position restored after perft" name)
             (progn (perft p 3) (pos-to-fen p)) before))))
(check "FEN round trip"
       (pos-to-fen (pos-from-fen "r3k2r/8/8/3pP3/8/8/8/R3K2R w Kq d6 4 20"))
       "r3k2r/8/8/3pP3/8/8/8/R3K2R w Kq d6 4 20")
(check "copy-position is independent"
       (let* ((p (pos-from-fen +start-fen+)) (c (copy-position p)))
         (make-move c (parse-uci-move c "e2e4"))
         (pos-to-fen p))
       +start-fen+)

(section "notation")
(flet ((san (fen uci)
         (let ((p (pos-from-fen fen)))
           (move-san p (parse-uci-move p uci)))))
  (check "pawn push" (san +start-fen+ "e2e4") "e4")
  (check "knight move" (san +start-fen+ "g1f3") "Nf3")
  (check "castle short" (san "r3k2r/8/8/8/8/8/8/R3K2R w KQkq - 0 1" "e1g1") "O-O")
  (check "castle long" (san "r3k2r/8/8/8/8/8/8/R3K2R b KQkq - 0 1" "e8c8") "O-O-O")
  (check "file disambiguation" (san "4k3/8/8/8/8/8/4K3/R6R w - - 0 1" "a1d1") "Rad1")
  (check "rank disambiguation" (san "4k3/8/8/R7/8/8/8/R3K3 w - - 0 1" "a1a3") "R1a3")
  (check "capture promotion with check"
         (san "3rk3/4P3/8/8/8/8/8/4K3 w - - 0 1" "e7d8q") "exd8=Q+")
  (check "en passant" (san "4k3/8/8/3pP3/8/8/8/4K3 w - d6 0 1" "e5d6") "exd6")
  (check "checkmate suffix"
         (san "6k1/5ppp/8/8/8/8/8/R3K3 w - - 0 1" "a1a8") "Ra8#"))

(section "game rules")
(check "stalemate has no legal move and no check"
       (let ((p (pos-from-fen "7k/5Q2/6K1/8/8/8/8/8 b - - 0 1")))
         (list (has-legal-move-p p) (in-check-p p)))
       '(nil nil))
(check "K+N vs K is insufficient material"
       (insufficient-material-p (pos-from-fen "8/8/4k3/8/8/2N5/8/4K3 w - - 0 1")) t)
(check "K+R vs K is sufficient material"
       (insufficient-material-p (pos-from-fen "8/8/4k3/8/8/2R5/8/4K3 w - - 0 1")) nil)
(check "repetition is counted"
       (let ((p (pos-from-fen +start-fen+)))
         (dolist (uci '("g1f3" "g8f6" "f3g1" "f6g8" "g1f3" "g8f6" "f3g1" "f6g8"))
           (make-move p (parse-uci-move p uci)))
         (repetition-count p))
       2)

(section "evaluation")
(check "start position is balanced" (evaluate (pos-from-fen +start-fen+)) 0)
(check "evaluation is colour-symmetric"
       (let ((white (pos-from-fen "r1bqk2r/pppp1ppp/2n2n2/2b1p3/2B1P3/2NP1N2/PPP2PPP/R1BQK2R w KQkq - 0 1"))
             (black (pos-from-fen "r1bqk2r/ppp2ppp/2np1n2/2b1p3/2B1P3/2N2N2/PPPP1PPP/R1BQK2R b KQkq - 0 1")))
         (= (evaluate white) (evaluate black)))
       t)
(check "breakdown total equals evaluate"
       (let ((p (pos-from-fen "r3k2r/p1ppqpb1/bn2pnp1/3PN3/1p2P3/2N2Q1p/PPPBBPPP/R3K2R w KQkq - 0 1")))
         (= (jget (eval-breakdown p) "total") (evaluate p)))
       t)

(section "static exchange evaluation")
(flet ((exchange (fen uci)
         (let ((p (pos-from-fen fen)))
           (see p (parse-uci-move p uci)))))
  (check "taking an undefended pawn wins it"
         (exchange "4k3/8/8/3p4/8/8/3R4/4K3 w - - 0 1" "d2d5") 100)
  (check "rook takes a pawn defended by a pawn: loses rook for pawn"
         (exchange "4k3/8/4p3/3p4/8/8/3R4/4K3 w - - 0 1" "d2d5") -400)
  (check "a second rook behind the first is seen through (x-ray)"
         (exchange "4k3/8/4p3/3p4/8/8/3R4/3RK3 w - - 0 1" "d2d5") -300)
  (check "knight takes a defended knight: even"
         (exchange "4k3/8/2p5/3n4/8/2N5/8/4K3 w - - 0 1" "c3d5") 0)
  (check "pawn takes a defended queen: wins queen for pawn"
         (exchange "4k3/8/2p5/3q4/4P3/8/8/4K3 w - - 0 1" "e4d5") 800)
  (check "the side to recapture may decline a losing recapture"
         ;; Black's queen is the only defender: retaking would lose it to the rook behind.
         (exchange "3qk3/8/8/3p4/8/8/3R4/3RK3 w - - 0 1" "d2d5") 100)
  ;; Added for the credibility audit (milestone 5).
  (check "rook takes a queen defended by a pawn: wins queen for rook"
         (exchange "4k3/8/4p3/3q4/8/8/3R4/4K3 w - - 0 1" "d2d5") 400)
  (check "queen takes a pawn defended by a pawn: loses queen for pawn"
         (exchange "4k3/8/4p3/3p4/8/8/3Q4/4K3 w - - 0 1" "d2d5") -800)
  (check "bishop takes a defended knight: even, less the 10 a bishop is rated above a knight"
         ;; A bishop is counted 10 above a knight, so this is "even" within the -50 margin used for bad captures.
         (exchange "4k3/8/2p5/3n4/4B3/8/8/4K3 w - - 0 1" "e4d5") -10)
  (check "two attackers against one defender win the pawn"
         (exchange "4k3/8/4p3/3p4/4P3/2N5/8/4K3 w - - 0 1" "e4d5") 100)
  (check "a king may not recapture into a second attacker"
         (exchange "4k3/4p3/8/8/8/8/4R3/4RK2 w - - 0 1" "e2e7") 100)
  (check "a king recaptures when nothing else attacks the square"
         (exchange "4k3/4p3/8/8/8/8/4R3/5K2 w - - 0 1" "e2e7") -400)
  (check "a bishop behind a pawn joins in once the pawn has captured (x-ray on a diagonal)"
         ;; e4xd5, e6xd5, then the bishop on f3 retakes: pawn for pawn, and a pawn up.
         (exchange "4k3/8/4p3/3p4/4P3/5B2/8/4K3 w - - 0 1" "e4d5") 100)
  (check "capturing while promoting counts the new queen"
         (exchange "r3k3/1P6/8/8/8/8/8/4K3 w - - 0 1" "b7a8q") 1300)
  (check "en passant wins a pawn"
         (exchange "4k3/8/8/3pP3/8/8/8/4K3 w - d6 0 1" "e5d6") 100)
  ;; A known limit, pinned down so it cannot change unnoticed: the exchange
  ;; count works from attacked squares and does not know the e6 pawn is pinned
  ;; to its king and so cannot really recapture. The true answer is +300.
  (check "a pinned defender is still counted as a defender (documented limit)"
         (exchange "4k3/8/4p3/3n4/8/2N5/8/4RK2 w - - 0 1" "c3d5") 0))
(check "exchange evaluation leaves the board untouched"
       (let* ((fen "r3k2r/p1ppqpb1/bn2pnp1/3PN3/1p2P3/2N2Q1p/PPPBBPPP/R3K2R w KQkq - 0 1")
              (p (pos-from-fen fen)))
         (dolist (m (legal-moves p)) (see p m))
         (pos-to-fen p))
       "r3k2r/p1ppqpb1/bn2pnp1/3PN3/1p2P3/2N2Q1p/PPPBBPPP/R3K2R w KQkq - 0 1")

(section "feature switches")
(flet ((best (fen depth)
         (tt-clear)
         (let ((p (pos-from-fen fen)))
           (move-uci (search-result-best-move (search-position p :max-depth depth))))))
  (set-engine-features :activity nil :see nil :lmr nil :aspiration nil :delta nil)
  (check "first engine (all features off) still mates in 2"
         (best "7k/8/5K2/8/8/8/8/6R1 w - - 0 1" 4) "f6f7")
  (check "first engine evaluates the start position as balanced"
         (evaluate (pos-from-fen +start-fen+)) 0)
  (set-engine-features)
  (check "full engine finds the quiet first move of a mate in 2"
         ;; Kf7 is a quiet king move tried late: reductions must not hide it.
         (best "7k/8/5K2/8/8/8/8/6R1 w - - 0 1" 4) "f6f7")
  (check "full engine finds the knight fork"
         (best "4k3/8/8/8/3n4/8/8/Q3K3 b - - 0 1" 4) "d4c2")
  (check "breakdown includes the new terms and still sums to evaluate"
         (let* ((p (pos-from-fen "r1bq1rk1/ppp2ppp/2n1pn2/3p4/3P1B2/2P1PN2/PP3PPP/RN1QKB1R w KQ - 0 1"))
                (b (eval-breakdown p)))
           (and (integerp (jget b "activity")) (integerp (jget b "kingSafety"))
                (= (jget b "total") (evaluate p))))
         t))

(section "difficulty levels")
(let ((novice (find-level "novice")))
  (labels ((novice-moves (fen trials)
             ;; Every distinct move Novice chooses over TRIALS choices.
             (let ((p (pos-from-fen fen))
                   (state (sb-ext:seed-random-state 7))
                   (moves '()))
               (apply-level-features novice)
               (tt-clear)
               (let ((r (search-position p :max-depth (level-depth novice))))
                 (dotimes (i trials)
                   (pushnew (choose-level-move p r novice state) moves)))
               (set-engine-features)
               moves))
           (uci-list (moves) (sort (mapcar #'move-uci moves) #'string<))
           (gives-material-away-p (fen move)
             ;; After MOVE, can the opponent win a minor piece or more at once?
             (let ((p (pos-from-fen fen)))
               (make-move p move)
               (some (lambda (reply) (and (move-capture-p reply) (>= (see p reply) 300)))
                     (legal-moves p)))))
    (check "novice varies its first move"
           (> (length (novice-moves +start-fen+ 40)) 1) t)
    (check "novice never passes up a mate in one"
           (uci-list (novice-moves "6k1/5ppp/8/8/8/8/8/R3K3 w - - 0 1" 40)) '("a1a8"))
    (check "novice takes a free queen, nothing else comes close"
           (uci-list (novice-moves "4k3/8/8/3q4/8/8/3R4/4K3 w - - 0 1" 40)) '("d2d5"))
    (let ((fen "4k3/8/2p5/3p4/4Q3/8/8/4K3 w - - 0 1")) ; the queen is attacked by a pawn
      (check "novice never leaves a piece to be taken next move"
             (notany (lambda (m) (gives-material-away-p fen m)) (novice-moves fen 60)) t))
    (let ((fen "r1bqkbnr/pppp1ppp/2n5/4p3/2B1P3/5N2/PPPP1PPP/RNBQK2R b KQkq - 0 1"))
      (check "novice gives nothing away in an ordinary opening position"
             (notany (lambda (m) (gives-material-away-p fen m)) (novice-moves fen 60)) t))))
(check "club and expert always play the search's best move"
       (let* ((p (pos-from-fen +start-fen+))
              (r (progn (tt-clear) (search-position p :max-depth 4))))
         (list (multiple-value-list (choose-level-move p r (find-level "club")))
               (multiple-value-list (choose-level-move p r (find-level "expert")))))
       (let* ((p (pos-from-fen +start-fen+))
              (best (search-result-best-move (progn (tt-clear) (search-position p :max-depth 4)))))
         (list (list best t) (list best t))))
(check "a level's depth and time respect the server's ceilings"
       (let ((g (make-game)) (*max-depth* 7) (*max-move-time-ms* 1500))
         (set-game-level g (find-level "expert"))
         (list (game-level g) (game-depth g) (game-move-time-ms g)))
       '("expert" 7 1500))
(check "the explanation is about the move played, not the one passed over"
       (let* ((p (pos-from-fen +start-fen+))
              (r (progn (tt-clear) (search-position p :max-depth 3)))
              (other (find (search-result-best-move r) (legal-moves p) :test #'/=))
              (fields (build-explanation p (search-line p other 3) nil :play "the note")))
         (list (string= (jget (getf-string fields "move") "uci") (move-uci other))
               (jget (first (getf-string fields "items")) "text")))
       '(t "the note"))

(section "search")
(flet ((best (fen depth)
         (tt-clear)
         (let ((p (pos-from-fen fen)))
           (move-uci (search-result-best-move (search-position p :max-depth depth))))))
  (check "mate in 1 (back rank)" (best "6k1/5ppp/8/8/8/8/8/R3K3 w - - 0 1" 3) "a1a8")
  (check "mate in 2 (Kf7 then Rh1#)" (best "7k/8/5K2/8/8/8/8/6R1 w - - 0 1" 4) "f6f7")
  (check "wins a hanging queen" (best "4k3/8/8/3q4/8/8/3R4/4K3 w - - 0 1" 3) "d2d5")
  (check "black finds the knight fork of king and queen"
         (best "4k3/8/8/8/3n4/8/8/Q3K3 b - - 0 1" 4) "d4c2")
  (check "avoids stalemating when a win is available"
         (not (string= (best "7k/8/5QK1/8/8/8/8/8 w - - 0 1" 4) "f6f7")) t))
(check "search is deterministic"
       (flet ((run ()
                (tt-clear)
                (let ((r (search-position (pos-from-fen +start-fen+) :max-depth 5)))
                  (list (move-uci (search-result-best-move r)) (search-result-score r)
                        (search-result-nodes r)))))
         (equal (run) (run)))
       t)
(check "search leaves the caller's position untouched"
       (let ((p (pos-from-fen +start-fen+)))
         (search-position p :max-depth 4)
         (pos-to-fen p))
       +start-fen+)
(check "stop function aborts promptly"
       (let ((r (progn (tt-clear)
                       (search-position (pos-from-fen +start-fen+) :max-depth 30
                                                                   :stop-fn (lambda () t)))))
         (< (search-result-depth r) 8))
       t)
(check "principal variation is a legal line"
       (let* ((p (pos-from-fen "r1bqkbnr/pppp1ppp/2n5/4p3/2B1P3/5N2/PPPP1PPP/RNBQK2R b KQkq - 0 1"))
              (r (progn (tt-clear) (search-position p :max-depth 5))))
         (= (length (pv-san p (search-result-pv r))) (length (search-result-pv r))))
       t)

(section "Prolog unavailable")
;; The engine must keep playing, and say so, when the knowledge layer cannot
;; be started. A program name that does not exist stands in for a broken install.
(let ((*swipl-program* "symchess-no-such-prolog")
      (*error-output* (make-broadcast-stream)) ; the bridge logs the failure; keep output clean
      (p (pos-from-fen "r1bqkbnr/ppp2ppp/2np4/1B2p3/4P3/5N2/PPPP1PPP/RNBQK2R w KQkq - 3 4")))
  (stop-prolog)
  (let* ((analysis (symbolic-analysis p))
         (hints (symbolic-hints p analysis))
         (result (progn (tt-clear) (search-position p :max-depth 4 :hints hints)))
         (fields (build-explanation p result analysis))
         (items (getf-string fields "items")))
    (check "analysis is NIL, not an error" analysis nil)
    (check "no line-end facts are invented either"
           (expected-facts p (search-result-pv result)) nil)
    (check "no ordering hints are invented" hints nil)
    (check "search still returns a legal move"
           (and (member (search-result-best-move result) (legal-moves p)) t) t)
    (check "symbolic_analysis message reports unavailable"
           (getf-string (symbolic-fields 1 analysis) "status") "unavailable")
    (check "explanation says it is search-only"
           (and (find-if (lambda (item)
                           (and (string= (jget item "source") "prolog")
                                (search "unavailable" (jget item "text"))))
                         items)
                t)
           t)
    (check "explanation still carries the measured search facts"
           (and (find "measured" items :key (lambda (item) (jget item "status")) :test #'string=)
                t)
           t)))
(stop-prolog)

(section "where the line leads")
;; These need a working Prolog. If it cannot be started they are reported as
;; skipped rather than failed: the engine is specified to work without it.
(let* ((p (pos-from-fen "r3k3/8/8/1N6/8/8/8/4K3 w - - 0 1"))
       (fork (parse-uci-move p "b5c7"))
       (reply (let ((q (copy-position p)))
                (make-move q fork)
                (first (legal-moves q)))))
  (if (null (symbolic-analysis p))
      (format t "  skip  Prolog is not available~%")
      (let ((facts (expected-facts p (list fork reply))))
        (check "a one-move line has no 'end of the line' to describe"
               (expected-facts p (list fork)) nil)
        (check "at most three facts are reported" (<= (length facts) 3) t)
        (check "every reported fact is a tactical kind with a sentence"
               (every (lambda (f)
                        (and (member (jget f "kind") *line-end-kinds* :test #'equal)
                             (plusp (length (jget f "text")))))
                      facts)
               t)
        (check "the explanation says where the line leads"
               (let* ((sample (list (obj "kind" "fork" "text" "A fork." "squares" '("c7"))))
                      (r (progn (tt-clear) (search-position p :max-depth 3)))
                      (items (getf-string (build-explanation p r nil :play nil sample) "items")))
                 (and (find "At the end of the expected line: A fork." items
                            :key (lambda (i) (jget i "text")) :test #'string=)
                      t))
               t))))

(section "replaying a line")
(let* ((p (pos-from-fen "r3k3/8/8/1N6/8/8/8/4K3 w - - 0 1"))
       (fork (parse-uci-move p "b5c7"))
       (q (let ((q (copy-position p))) (make-move q fork) q))
       (reply (first (legal-moves q)))
       (steps (line-replay-steps p (list fork reply)))
       (before (pos-to-fen p)))
  (check "one step for the start and one per move" (length steps) 3)
  (check "the first step is the starting position, with no move"
         (list (jget (first steps) "fen") (jget (first steps) "move")) (list before :null))
  (check "each later step names its move and who made it"
         (list (jget (jget (second steps) "move") "san") (jget (second steps) "by"))
         (list "Nc7+" "white"))
  (check "a step reports check on the king's square" (jget (second steps) "check") "e8")
  (check "the step's board is the position after the move"
         (jget (jget (second steps) "board") "c7") "wN")
  (check "the position passed in is left alone" (pos-to-fen p) before)
  (check "a move that is not legal ends the line there"
         (length (line-replay-steps p (list fork fork))) 2)
  (check "a long line is cut to the step limit"
         (let ((*line-steps* 1)) (length (line-replay-steps p (list fork reply)))) 2))
(let* ((p (pos-from-fen "6k1/5ppp/8/8/8/8/8/R5K1 w - - 0 1"))
       (steps (line-replay-steps p (list (parse-uci-move p "a1a8")))))
  (check "a step that ends the game says checkmate and asks Prolog nothing"
         (list (jget (second steps) "checkmate") (jget (second steps) "facts"))
         (list :true '())))
(stop-prolog)

(section "comparing two positions")
(flet ((fact (key kind) (obj "key" key "kind" kind "text" key)))
  (let ((before (obj "facts" (list (fact "a" "pin") (fact "b" "hanging") (fact "p" "pawn_break"))))
        (after (obj "facts" (list (fact "a" "pin") (fact "c" "fork")))))
    (multiple-value-bind (added removed) (fact-delta before after)
      (check "a fact only in the later position is added"
             (mapcar (lambda (f) (jget f "key")) added) '("c"))
      (check "a fact only in the earlier position is removed, and a kept one is neither"
             (mapcar (lambda (f) (jget f "key")) removed) '("b"))
      (check "facts that exist only for the side to move are left out of the comparison"
             (find "p" removed :key (lambda (f) (jget f "key")) :test #'equal) nil))
    (check "with no analysis on either side nothing is claimed"
           (multiple-value-list (fact-delta nil nil)) '(nil nil))))
(check "verdict bands"
       (mapcar #'loss-verdict '(0 15 16 60 61 200 201 900))
       '("as_good" "as_good" "inaccuracy" "inaccuracy" "mistake" "mistake" "blunder" "blunder"))
(check "throwing away a lot while staying no worse is a missed chance, not a blunder"
       (list (loss-verdict 360 32) (loss-verdict 360 -128) (loss-verdict 40 500))
       '("missed_chance" "blunder" "inaccuracy"))
(check "term changes are after minus before"
       (jget (term-delta (obj "material" 100 "activity" 5) (obj "material" -200 "activity" 30)) "material")
       -300)
(let* ((terms-a (obj "material" 0 "placement" 0 "pawnStructure" 0 "bishopPair" 0 "activity" 0 "kingSafety" 0 "total" 0))
       (terms-b (obj "material" -300 "placement" 0 "pawnStructure" 0 "bishopPair" 0 "activity" 0 "kingSafety" 0 "total" -300))
       (before (list :score 20 :terms terms-a :analysis nil))
       (after (list :score -290 :terms terms-b :analysis nil))
       (dropped (list :same nil :best-san "Nc3" :best-score 20 :move-score -290 :depth 5))
       (change (review-change "Nxe5" 1 before after dropped)))
  (check "the starting position has no change to report" (review-change "x" 1 nil before nil) :null)
  (check "a move far worse than the search's choice is a blunder"
         (list (jget change "verdict") (jget change "lossCp") (jget change "best")) '("blunder" 310 "Nc3"))
  (check "it says which move the search preferred"
         (and (search "preferred Nc3" (first (jget change "lines"))) t) t)
  (check "the search's own move is never marked down, whatever the scores did afterwards"
         (let ((c (review-change "Rxd7" -1 before after
                                 (list :same t :best-san "Rxd7" :best-score -143 :move-score -143 :depth 5))))
           (list (jget c "verdict") (jget c "lossCp")))
         '("best" 0))
  (check "it names the evaluator's term when the position itself accounts for the change"
         (and (find-if (lambda (line) (search "material -3.00" line)) (jget change "lines")) t) t)
  (check "it does not blame the evaluator's terms when they moved the other way"
         (let ((c (review-change "e5" -1 (list :score 0 :terms terms-b :analysis nil)
                                 (list :score 80 :terms terms-a :analysis nil) nil)))
           (and (find-if (lambda (line) (search "what the search sees ahead" line)) (jget c "lines")) t))
         nil)
  (check "a change the standing position cannot explain is put down to the search"
         (let ((c (review-change "Qe7" -1 (list :score 100 :terms terms-a :analysis nil)
                                 (list :score 300 :terms terms-a :analysis nil) nil)))
           (and (find-if (lambda (line) (search "what the search sees ahead" line)) (jget c "lines")) t))
         t)
  (check "a small change is called small"
         (let ((c (review-change "a3" 1 before (list :score 10 :terms terms-a :analysis nil) nil)))
           (and (search "barely moved" (first (jget c "lines"))) t))
         t)
  (check "no verdict without a comparison, and no score where the game has ended"
         (let ((c (review-change "Qh7#" 1 before (list :score nil :terms terms-a :analysis nil) nil)))
           (list (jget c "verdict") (jget c "after")))
         '(:null :null)))

(section "why not this move?")
;; Search-only here; the Prolog parts are exercised end to end and by the benchmark.
(let ((*swipl-program* "symchess-no-such-prolog")
      (*error-output* (make-broadcast-stream)))
  (stop-prolog)
  (flet ((compare (fen uci)
           (let* ((p (pos-from-fen fen))
                  (move (parse-uci-move p uci))
                  (best (progn (tt-clear) (search-position p :max-depth 4)))
                  (alt (if (= move (search-result-best-move best))
                           best
                           (search-line p move (search-result-depth best)))))
             (build-counterfactual p best alt nil))))
    (let ((bad (compare "4k3/8/4p3/3p4/8/8/3Q4/4K3 w - - 0 1" "d2d5")))
      (check "giving up the queen for a pawn is called a blunder"
             (getf-string bad "verdict") "blunder")
      (check "the loss is reported in centipawns"
             (> (getf-string bad "lossCp") 500) t)
      (check "the line shown is the one that follows the asked move"
             (first (getf-string bad "line")) "Qxd5")
      (check "the reply that punishes it is in that line"
             (second (getf-string bad "line")) "exd5")
      (check "it says the comparison is search-only without Prolog"
             (and (find-if (lambda (i) (search "search-only" (jget i "text")))
                           (getf-string bad "items"))
                  t)
             t)
      (check "arrows: the asked move, the engine's move, the reply"
             (mapcar (lambda (v) (jget v "style")) (getf-string bad "viz"))
             '("asked" "pv" "threat")))
    (let ((same (compare "6k1/5ppp/8/8/8/8/8/R3K3 w - - 0 1" "a1a8")))
      (check "asking about the engine's own move says so"
             (list (getf-string same "verdict") (getf-string same "isBest") (getf-string same "lossCp"))
             '("best" :true :null)))
    ;; A warning about a sacrifice that mates. Prolog's reply is written out by
    ;; hand here, so the check runs without Prolog.
    (let* ((fen "1r4k1/5ppp/8/8/8/8/3Q1PPP/3R2K1 w - - 0 1")
           (p (pos-from-fen fen))
           (warning (obj "kind" "hangs_piece" "score" -960 "targets" (list "d8")
                         "text" "the queen on d8 can be taken for less than it is worth."
                         "facts" '()))
           (analysis (obj "facts" '() "plans" '()
                          "moves" (list (obj "uci" "d2d8" "score" -660 "motifs" (list warning)))))
           (best (progn (tt-clear) (search-position p :max-depth 4)))
           (answer (build-counterfactual p best best analysis))
           (item (find "hangs_piece" (getf-string answer "items")
                       :key (lambda (i) (jget i "motif")) :test #'equal)))
      (check "the search finds the queen sacrifice that mates"
             (move-uci (search-result-best-move best)) "d2d8")
      (check "a warning about a sacrifice the search rates best is overruled, not confirmed"
             (jget item "status") "overruled")
      (check "and the sentence says the material really is given up"
             (and (search "still the move the search would play itself: a sacrifice" (jget item "text")) t) t)
      ;; The other way round: the best move mates, the asked move just loses the queen.
      (let* ((bad-move (parse-uci-move p "d2b4"))
             (hang (obj "kind" "hangs_piece" "score" -960 "targets" (list "b4")
                        "text" "the queen on b4 can be taken for less than it is worth." "facts" '()))
             (analysis (obj "facts" '() "plans" '()
                            "moves" (list (obj "uci" "d2b4" "score" -960 "motifs" (list hang)))))
             (alt (search-line p bad-move (search-result-depth best)))
             (item (find "hangs_piece" (getf-string (build-counterfactual p best alt analysis) "items")
                         :key (lambda (i) (jget i "motif")) :test #'equal)))
        (check "a warning about a move that is not a sacrifice is not excused because a mate was on"
               (jget item "status") "confirmed")))
    (check "the position is left as it was"
           (let ((p (pos-from-fen "4k3/8/4p3/3p4/8/8/3Q4/4K3 w - - 0 1")))
             (build-counterfactual p (search-position p :max-depth 3)
                                   (search-line p (parse-uci-move p "d2d5") 3) nil)
             (pos-to-fen p))
           "4k3/8/4p3/3p4/8/8/3Q4/4K3 w - - 0 1")))
(stop-prolog)

(section "where a claim comes from")
(let ((plain (explanation-item "search" "measured" "x"))
      (motif (explanation-item "prolog" "confirmed" "y" :motif "creates_fork" :facts '("f2")
                               :check "check:capture_on_target" :basis "because")))
  (check "a sentence with nothing stated has nulls, not missing fields"
         (list (jget plain "rule") (jget plain "check") (jget plain "basis") (jget plain "facts"))
         '(:null :null :null ()))
  (check "a sentence about a motif names that motif's rule"
         (jget motif "rule") "motif:creates_fork")
  (check "it carries its check, its basis and the facts it rests on"
         (list (jget motif "check") (jget motif "basis") (jget motif "facts"))
         '("check:capture_on_target" "because" ("f2"))))

(let ((ids (mapcar #'first *engine-rules*)))
  (check "the engine's own rule ids are unique"
         (= (length ids) (length (remove-duplicates ids :test #'string=))) t)
  (check "every one has a place in the source and a description"
         (every (lambda (rule) (and (plusp (length (fourth rule))) (plusp (length (fifth rule)))))
                *engine-rules*)
         t))

;; Without Prolog the index still lists the engine's side, and says it is incomplete.
(let ((*swipl-program* "symchess-no-such-prolog")
      (*error-output* (make-broadcast-stream))
      (*rule-index* nil))
  (stop-prolog)
  (let* ((fields (rule-index-fields))
         (rules (getf-string fields "rules")))
    (check "without Prolog the rule index says so" (getf-string fields "status") "unavailable")
    (check "and still lists the engine's own measurements and checks"
           (and (find "check:material_gain" rules :key (lambda (r) (jget r "id")) :test #'string=) t)
           t)
    (check "an incomplete index is not kept" *rule-index* nil))
  ;; Every sentence of a search-only explanation still says where it came from.
  (let* ((p (pos-from-fen "r1bqkbnr/ppp2ppp/2np4/1B2p3/4P3/5N2/PPPP1PPP/RNBQK2R w KQkq - 3 4"))
         (result (progn (tt-clear) (search-position p :max-depth 4)))
         (fields (build-explanation p result nil))
         (items (getf-string fields "items"))
         (known (mapcar #'first *engine-rules*)))
    (check "every sentence names a rule the index knows"
           (every (lambda (item) (member (jget item "rule") known :test #'equal)) items)
           t)
    (check "every sentence that is not a measurement has a check and a basis"
           (every (lambda (item)
                    (or (string= (jget item "status") "measured")
                        (and (stringp (jget item "check")) (stringp (jget item "basis")))))
                  items)
           t)
    (check "with no Prolog there is nothing to agree or disagree about"
           (let ((a (getf-string fields "agreement")))
             (list (jget a "confirmed") (jget a "overruled") (jget a "sameMove")))
           '(0 0 :null))))
(stop-prolog)

(let* ((items (list (explanation-item "prolog" "confirmed" "a")
                    (explanation-item "prolog" "overruled" "b")
                    (explanation-item "prolog" "overruled" "c")
                    (explanation-item "prolog" "heuristic" "d")
                    (explanation-item "search" "measured" "e")))
       (differ (agreement-fields items "Nxe5" "Nc3"))
       (agree (agreement-fields items "Nc3" "Nc3")))
  (check "agreement is counted from Prolog's sentences only"
         (list (jget differ "confirmed") (jget differ "unconfirmed")
               (jget differ "overruled") (jget differ "unchecked"))
         '(1 0 2 1))
  (check "it says when Prolog's top move is not the search's"
         (list (jget differ "prologTop") (jget differ "searchMove") (jget differ "sameMove"))
         '("Nxe5" "Nc3" :false))
  (check "and when it is" (jget agree "sameMove") :true))

(section "reading standard notation")
(let ((fens '("rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1"
              "r3k2r/p1ppqpb1/bn2pnp1/3PN3/1p2P3/2N2Q1p/PPPBBPPP/R3K2R w KQkq - 0 1"
              "r3k2r/8/8/8/8/8/8/R3K2R b KQkq - 0 1"
              "4k3/1P6/8/8/8/8/6p1/4K2R b K - 0 1"
              "rnbqkbnr/ppp1pppp/8/8/3pP3/8/PPPP1PPP/RNBQKBNR b KQkq e3 0 2"
              "4k3/8/8/8/8/8/8/N3K1NN w - - 0 1")))
  (check "the engine's own notation reads back as the same move, for every legal move"
         (loop for fen in fens
               always (let ((p (pos-from-fen fen)))
                        (every (lambda (m) (eql (parse-san-move p (move-san p m)) m))
                               (legal-moves p))))
         t))
(let ((p (pos-from-fen "r3k2r/p1ppqpb1/bn2pnp1/3PN3/1p2P3/2N2Q1p/PPPBBPPP/R3K2R w KQkq - 0 1")))
  (flet ((reads (text) (let ((m (parse-san-move p text))) (and m (move-uci m)))))
    (check "check marks and annotations are ignored" (reads "Nxf7!?") "e5f7")
    (check "castling may be written with zeros" (reads "0-0") "e1g1")
    (check "more disambiguation than needed is accepted" (reads "Ne5xf7") "e5f7")
    (check "a move that is not legal is refused" (reads "Qh8") nil)
    (check "nonsense is refused" (reads "hello") nil)
    (check "a pawn move is not mistaken for a piece move" (reads "a3") "a2a3")))
(check "an ambiguous description is refused rather than guessed"
       (parse-san-move (pos-from-fen "4k3/8/8/8/8/8/8/1N2KN2 w - - 0 1") "Nd2") nil)
(check "promotion with or without the equals sign"
       (let ((p (pos-from-fen "4k3/1P6/8/8/8/8/8/4K3 w - - 0 1")))
         (list (move-uci (parse-san-move p "b8=Q")) (move-uci (parse-san-move p "b8N"))))
       '("b7b8q" "b7b8n"))

(section "reading a game")
(defparameter *opera-game* "[Event \"A night at the opera\"]
[White \"Morphy\"]
[Black \"Duke of Brunswick and Count Isouard\"]
[Result \"1-0\"]

1. e4 e5 2. Nf3 d6 3. d4 Bg4 {a weak move} 4. dxe5 Bxf3 5. Qxf3 dxe5 6. Bc4 Nf6
7. Qb3 Qe7 8. Nc3 c6 9. Bg5 b5 (9... Na6 10. Bxf6 (10. O-O) gxf6) 10. Nxb5! cxb5
11. Bxb5+ Nbd7 12. O-O-O Rd8 13. Rxd7 $1 Rxd7 14. Rd1 Qe6 15. Bxd7+ Nxd7
16. Qb8+ Nxb8 17. Rd8# 1-0")
(let* ((game (read-pgn-game *opera-game*))
       (end (let ((p (copy-position (getf game :start))))
              (dolist (m (getf game :moves)) (make-move p m))
              p)))
  (check "every move of a real game is read" (length (getf game :moves)) 33)
  (check "no error is reported" (getf game :error) nil)
  (check "the last move is the mate" (first (last (getf game :sans))) "Rd8#")
  (check "the final position is checkmate"
         (and (in-check-p end) (not (has-legal-move-p end))) t)
  (check "comments, variations and glyphs are skipped"
         (subseq (getf game :sans) 17 20) '("b5" "Nxb5" "cxb5"))
  (check "tags are kept" (cdr (assoc "White" (getf game :tags) :test #'string=)) "Morphy")
  (check "the result is read" (getf game :result) "1-0"))
(let ((game (read-pgn-game "1. e4 e5 2. Ke3 Nc6 3. Nf3")))
  (check "an illegal move stops the reading there and keeps what came before"
         (list (getf game :sans) (subseq (getf game :error) 0 2))
         '(("e4" "e5") (3 "Ke3"))))
(check "a game that starts from a FEN tag"
       (getf (read-pgn-game "[FEN \"4k3/8/8/8/8/8/8/R3K3 w Q - 0 1\"] 1. O-O-O Ke7") :sans)
       '("O-O-O" "Ke7"))
(check "a bad FEN tag is reported, not signalled"
       (first (getf (read-pgn-game "[FEN \"nonsense\"] 1. e4") :error)) 0)
(check "text that is not a game yields no moves and an error"
       (let ((game (read-pgn-game "hello world")))
         (list (getf game :moves) (and (getf game :error) t)))
       '(nil t))
(check "only the first game of several is read"
       (getf (read-pgn-game "[Event \"one\"] 1. e4 e5 1-0 [Event \"two\"] 1. d4 d5 0-1") :sans)
       '("e4" "e5"))
(check "a long game is cut at the limit"
       (let ((*max-pgn-plies* 2))
         (let ((game (read-pgn-game "1. e4 e5 2. Nf3 Nc6")))
           (list (length (getf game :moves)) (first (getf game :error)))))
       '(2 3))

(section "universal chess interface")
(flet ((session (text)
         (let ((out (make-string-output-stream)))
           (uci-loop (make-string-input-stream text) out)
           (let ((lines '()) (all (get-output-stream-string out)))
             (with-input-from-string (s all)
               (loop for line = (read-line s nil) while line do (push line lines)))
             (nreverse lines)))))
  (let ((lines (session (format nil "uci~%isready~%position startpos moves e2e4 e7e5~%go depth 3~%quit~%"))))
    (check "it introduces itself and says it is ready"
           (list (first lines) (and (member "uciok" lines :test #'string=) t)
                 (and (member "readyok" lines :test #'string=) t))
           '("id name SymChess" t t))
    (check "a search reports its progress"
           (and (some (lambda (l) (search "info depth 3 score cp" l)) lines) t) t)
    (check "it ends with a legal best move for the position it was given"
           (let* ((best (first (last lines)))
                  (p (pos-from-fen +start-fen+)))
             (make-move p (parse-uci-move p "e2e4"))
             (make-move p (parse-uci-move p "e7e5"))
             (and (eql (mismatch "bestmove " best) 9)
                  (parse-uci-move p (subseq best 9))
                  t))
           t))
  (check "a mate is reported as a mate"
         (and (some (lambda (l) (search "score mate 1" l))
                    (session (format nil "position fen 6k1/5ppp/8/8/8/8/8/R3K3 w - - 0 1~%go depth 3~%quit~%")))
              t)
         t)
  (check "movetime ends the search and still gives a move"
         (let ((best (first (last (session (format nil "position startpos~%go movetime 100~%quit~%"))))))
           (eql (mismatch "bestmove " best) 9))
         t)
  (check "stop ends an unbounded search with a move"
         (let ((best (first (last (session (format nil "position startpos~%go infinite~%stop~%quit~%"))))))
           (eql (mismatch "bestmove " best) 9))
         t)
  (check "an unreadable position and an unknown command are reported, not fatal"
         (let ((lines (session (format nil "position fen nonsense~%flibble~%isready~%quit~%"))))
           (list (length lines) (first (last lines))))
         '(3 "readyok")))

(section "experiments")
(check "a configuration name stands for exact switches"
       (list (features-for "old") (features-for "lmr") (features-for "no-see") (features-for "new"))
       '((:activity nil :see nil :lmr nil :aspiration nil :delta nil :futility nil :qchecks nil :nullr nil)
         (:activity nil :see nil :lmr t :aspiration nil :delta nil :futility nil :qchecks nil :nullr nil)
         (:activity t :see nil :lmr t :aspiration t :delta t :futility t :qchecks t :nullr t)
         (:activity t :see t :lmr t :aspiration t :delta t :futility t :qchecks t :nullr t)))
(check "the 0.7 engine can be reproduced: its five features, none of the later three"
       (features-for "v07")
       '(:activity t :see t :lmr t :aspiration t :delta t :futility nil :qchecks nil :nullr nil))

(section "search changes since 0.7")
(flet ((quiet-score (fen)
         (quiesce (pos-from-fen fen) (make-sctx) (- +inf+) +inf+ 1))
       (nodes-at (configuration fen depth)
         (configure configuration)
         (tt-clear)
         (prog1 (search-result-nodes (search-position (pos-from-fen fen) :max-depth depth))
           (set-engine-features)))
       (move-at (configuration fen depth)
         (configure configuration)
         (tt-clear)
         (prog1 (move-uci (search-result-best-move (search-position (pos-from-fen fen) :max-depth depth)))
           (set-engine-features))))
  ;; Black is mated on h8. The quiescence search used to return the static
  ;; score here, a queen down but "fine".
  (check "a side that is mated cannot stand pat in quiescence"
         (quiet-score "7k/6Q1/6K1/8/8/8/8/8 b - - 0 1")
         (+ (- +mate+) 1))
  (check "nor is a check with an answer scored as mate"
         (> (quiet-score "7k/8/6K1/8/8/8/8/6Q1 b - - 0 1") (- +mate-bound+))
         t)
  (check "in check with one answer, quiescence plays it: the king takes the unguarded queen"
         (> (quiet-score "7k/6Q1/8/8/8/8/8/K7 b - - 0 1") -200)
         t)
  (check "without the switch it stands pat as it used to"
         (progn (set-engine-features :qchecks nil)
                (prog1 (> (quiet-score "7k/6Q1/6K1/8/8/8/8/8 b - - 0 1") (- +mate-bound+))
                  (set-engine-features)))
         t)
  (let ((kiwipete "r3k2r/p1ppqpb1/bn2pnp1/3PN3/1p2P3/2N2Q1p/PPPBBPPP/R3K2R w KQkq - 0 1")
        (italian "r1bqk1nr/pppp1ppp/2n5/2b1p3/2B1P3/5N2/PPPP1PPP/RNBQK2R w KQkq - 4 4"))
    (check "reverse futility pruning searches fewer positions to the same depth"
           (list (< (nodes-at "new" italian 6) (nodes-at "no-futility" italian 6))
                 (< (nodes-at "new" kiwipete 6) (nodes-at "no-futility" kiwipete 6)))
           '(t t))
    ;; Rxd8 is mate on the back rank.
    (check "the switches change the work, not the result: a back-rank mate is found either way"
           (list (move-at "new" "3r2k1/5ppp/8/8/8/8/5PPP/3RR1K1 w - - 0 1" 5)
                 (move-at "v07" "3r2k1/5ppp/8/8/8/8/5PPP/3RR1K1 w - - 0 1" 5))
           '("d1d8" "d1d8"))))
(check "an unknown configuration is an error, not a silent default"
       (handler-case (progn (features-for "turbo") :no-error) (error () :error))
       :error)
(check "only the hints configuration asks Prolog" (list (configure "new") (configure "hints")) '(nil t))
(set-engine-features)
(check "every listed configuration can be described"
       (every (lambda (entry)
                (let ((o (configuration-object (first entry))))
                  (and (plusp (length (jget o "description"))) (objp (jget o "features")))))
              *experiment-configurations*)
       t)

(let* ((positions '(("fork" "r3k2r/ppp2ppp/2n5/3N4/8/8/PPP2PPP/R3K2R w KQkq - 0 1")
                    ("ending" "8/5pk1/6p1/8/3R4/6P1/r4PK1/8 w - - 0 1")))
       (first-run (measure-depth "new" positions 3))
       (again (measure-depth "new" positions 3))
       (old (measure-depth "old" positions 3)))
  (check "a fixed-depth measure gives the same count every time"
         (jget first-run "nodes") (jget again "nodes"))
  (check "and the same moves" (jget first-run "moves") (jget again "moves"))
  (check "it searched every position to the depth asked"
         (list (jget first-run "positions") (jget first-run "depth") (length (jget first-run "moves")))
         '(2 3 2))
  (check "a different configuration does different work"
         (= (jget old "nodes") (jget first-run "nodes")) nil)
  (check "measuring leaves the engine with everything switched on"
         (list **eval-activity** **use-see** **use-lmr** **use-aspiration** **use-delta**)
         '(t t t t t)))

(let ((row (measure-labelled-moves
            "new"
            '(("mate" "6k1/5ppp/8/8/8/8/5PPP/4R1K1 w - - 0 1" ("e1e8") nil)
              ("wrong label" "6k1/5ppp/8/8/8/8/5PPP/4R1K1 w - - 0 1" ("g1h1") nil)
              ("avoided" "6k1/5ppp/8/8/8/8/5PPP/4R1K1 w - - 0 1" nil ("e1e8")))
            3 nil)))
  (check "a labelled move counts only when a right move is played and no wrong one"
         (list (jget row "right") (jget row "positions")
               (mapcar (lambda (m) (jget m "position")) (jget row "missed")))
         '(1 3 ("wrong label" "avoided"))))

(check "a match plays every opening with both colours and adds up"
       (let ((m (play-match "new" "new" 1 :openings '(("One opening" "e2e4" "e7e5")))))
         (list (jget m "games") (+ (jget m "wins") (jget m "draws") (jget m "losses"))))
       '(2 2))
(check "pretty JSON says the same as plain JSON"
       (let ((value (obj "a" 1 "list" '(1 2 3) "rows" (list (obj "x" "y" "ok" :true) (obj)) "none" '())))
         (equal (json-decode (with-output-to-string (out) (write-json-pretty value out)))
                (json-decode (json-encode value))))
       t)
(check "the source fingerprint is stable and 32 hex digits"
       (let ((a (source-digest)))
         (list (length a) (string= a (source-digest))))
       '(32 t))

(section "repairs to the milestone limits")
;; --- a draw nobody can win is scored as a draw, however the material looks
(flet ((score (fen depth)
         (tt-clear)
         (search-result-score (search-position (pos-from-fen fen) :max-depth depth))))
  (check "king and bishop against king and knight: one capture from a dead draw is seen as one"
         ;; Bxc6 leaves king and bishop against king. Before, that counted as a piece up.
         (< (abs (score "7k/8/2n5/8/4B3/8/8/K7 w - - 0 1" 4)) 100)
         t)
  (check "king and rook against king is still a win"
         (> (score "8/8/8/8/8/8/R7/K6k w - - 0 1" 4) 300)
         t)
  (check "a pawn is enough to keep playing"
         (> (score "8/8/8/8/8/4k3/4P3/4K3 w - - 0 1" 4) 0)
         t))

;; --- the level between Novice and Club
(let ((casual (find-level "casual")))
  (check "there are four levels, weakest first"
         (mapcar #'level-name *levels*) '("novice" "casual" "club" "expert"))
  (check "Casual looks further than Novice and less far than Club"
         (< (level-depth (find-level "novice")) (level-depth casual) (level-depth (find-level "club")))
         t)
  (check "Casual has the whole evaluation and a smaller margin than Novice"
         (list (level-full casual) (< 0 (level-margin casual) (level-margin (find-level "novice"))))
         '(t t))
  (apply-level-features casual)
  (let* ((p (pos-from-fen "6k1/5ppp/8/8/8/8/5PPP/4R1K1 w - - 0 1"))
         (r (progn (tt-clear) (search-position p :max-depth (level-depth casual)))))
    (check "Casual never trades a forced mate for variety"
           (move-uci (choose-level-move p r casual)) "e1e8"))
  (let* ((p (pos-from-fen "4k3/8/8/3n4/8/2Q5/8/4K3 w - - 0 1"))
         (r (progn (tt-clear) (search-position p :max-depth (level-depth casual))))
         (state (sb-ext:seed-random-state 7)))
    (check "Casual never picks a move that loses its queen, in fifty tries"
           (loop repeat 50
                 never (member (move-uci (choose-level-move p r casual state))
                               '("e1e2" "e1d1" "e1f1" "e1f2" "e1d2") :test #'string=))
           t)
    (check "its note names the level"
           (and (search "Casual level" (level-note p casual r (search-result-best-move r) t)) t)
           t))
  (set-engine-features))

;; --- ratings are worded as what one search to one depth prefers
(check "a rating against the move carries a caution about depth"
       (and (search "depth-6" (depth-caution "mistake" 6))
            (search "not proof" (depth-caution "mistake" 6))
            t)
       t)
(check "a missed chance is said to look exactly like a sacrifice the search cannot see"
       (and (search "sacrifice" (depth-caution "missed_chance" 5)) t) t)
(check "a rating that rests on a forced mate is not hedged as a matter of depth"
       (let ((text (depth-caution "blunder" 5 t)))
         (list (and (search "forced mate" text) t) (search "not proof" text)))
       '(t nil))
(check "no caution where the rating says nothing against the move"
       (list (depth-caution "best" 6) (depth-caution "as_good" 6)) '(nil nil))
(let ((*swipl-program* "symchess-no-such-prolog")
      (*error-output* (make-broadcast-stream)))
  (stop-prolog)
  (let* ((p (pos-from-fen "4k3/8/4p3/3p4/8/8/3Q4/4K3 w - - 0 1"))
         (best (progn (tt-clear) (search-position p :max-depth 4)))
         (alt (search-line p (parse-uci-move p "d2d5") 4))
         (answer (build-counterfactual p best alt nil))
         (same (build-counterfactual p best best nil)))
    (check "the summary of a comparison says at what depth it was made"
           (and (eql 0 (search "At depth 4 the search prefers" (getf-string answer "summary"))) t) t)
    (check "the comparison carries the caution"
           (and (search "not proof" (getf-string answer "caution")) t) t)
    (check "and none for the engine's own move" (getf-string same "caution") :null))
  (let* ((terms (obj "material" 0 "placement" 0 "pawnStructure" 0 "bishopPair" 0 "activity" 0 "kingSafety" 0 "total" 0))
         (snap (list :score 0 :terms terms :analysis nil))
         (lines (jget (review-change "Nxb5" 1 snap snap
                                     (list :same nil :best-san "Bg5" :best-score 150 :move-score 40 :depth 5))
                      "lines")))
    (check "a review line says at what depth the preference was formed"
           (and (eql 0 (search "At depth 5 the search preferred Bg5" (first lines))) t) t)
    (check "a missed chance in a review is followed by the caution"
           (and (search "depth-5 preference, not proof" (second lines)) t) t)))
(stop-prolog)

;; --- the clock, for matches against other programs
(check "a thirtieth of the clock when nothing else is known" (uci-time-for-move 60000 nil nil) 2000)
(check "most of the increment is added" (uci-time-for-move 60000 1000 nil) 2750)
(check "an equal share of the moves left before the time control" (uci-time-for-move 30000 nil 9) 3000)
(check "never more than half of what is left" (uci-time-for-move 100 5000 nil) 50)
(check "never less than 20 ms" (uci-time-for-move 30 nil nil) 20)

;; --- a tactical suite the full engine must keep solving
(load (merge-pathnames "credibility-positions.lisp" *load-truename*))
(let ((entries (loop for entry in (append *credibility-positions* *held-out-positions*
                                          *second-held-out-positions*)
                     for (id nil fen . keys) = entry
                     when (or (getf keys :best) (getf keys :avoid))
                       collect (list id fen (getf keys :best) (getf keys :avoid))))
      ;; Known and reported: the search takes a different winning route here.
      (known-misses '("held-hanging-pawn")))
  (let* ((row (measure-labelled-moves "new" entries 6 nil))
         (missed (mapcar (lambda (m) (jget m "position")) (jget row "missed"))))
    (check "the tactical suite has every labelled move from the benchmark sets"
           (>= (length entries) 36) t)
    (check "the full engine at depth 6 solves all of it but the known miss"
           (set-difference missed known-misses :test #'string=) nil)))

(section "clocks")
;; Every time here is a number handed to the clock, never the real one.
(labels ((timed (method base step &rest more)
           (let* ((g (make-game)) (*game* g))
             (cmd-set-time-control g (apply #'obj "baseMs" base "incrementMs" step "method" method more))
             g))
         (play (g uci at)
           (let ((*game* g) (*clock-now* at))
             (apply-move g (parse-uci-move (game-pos g) uci) "human")))
         (left (g side at) (let ((*clock-now* at)) (clock-remaining g side)))
         (opening (method)
           ;; White moves at 1 s (which starts the clocks), Black thinks 4 s, White thinks 7 s.
           (let ((g (timed method 60000 5000)))
             (play g "e2e4" 1000) (play g "e7e5" 5000) (play g "g1f3" 12000)
             g)))
  (let ((g (opening "increment")))
    (check "increment: the amount is added whatever was used" (list (game-clock-black g) (game-clock-white g))
           '(61000 58000)))
  (let ((g (opening "delay")))
    (check "delay: a move inside the delay costs nothing, and nothing is added"
           (list (game-clock-black g) (game-clock-white g)) '(60000 58000)))
  (let ((g (opening "bronstein")))
    (check "bronstein: the time used comes back, up to the amount"
           (list (game-clock-black g) (game-clock-white g)) '(60000 58000)))
  (let ((g (timed "delay" 60000 5000)))
    (play g "e2e4" 1000) (play g "e7e5" 5000)
    (check "delay: the main time stands still while the delay runs" (left g 1 8000) 60000)
    (check "delay: and how much delay is left is known" (let ((*clock-now* 8000)) (clock-delay-left g)) 2000)
    (check "delay: then the main time runs" (left g 1 11000) 59000)
    (check "delay: the side not on move is not running" (left g -1 11000) 60000))
  (let ((g (timed "bronstein" 60000 5000)))
    (play g "e2e4" 1000) (play g "e7e5" 5000)
    (check "bronstein: the main time runs at once" (left g 1 8000) 57000)
    (check "bronstein: there is no delay to show" (let ((*clock-now* 8000)) (clock-delay-left g)) nil))
  ;; Where the two differ: one second of main time, three seconds of thought.
  (let ((g (timed "delay" 1000 5000)))
    (play g "e2e4" 0)
    (check "delay: a second on the clock and a five second delay is six seconds to move" (play g "e7e5" 3000) t))
  (let ((g (timed "bronstein" 1000 5000)))
    (play g "e2e4" 0)
    (check "bronstein: a second on the clock is a second to move" (play g "e7e5" 3000) nil)
    (check "bronstein: and the flag falls" (list (game-status g) (game-winner g)) '("timeout" "white")))
  (let ((g (timed "increment" 60000 0 "blackBaseMs" 30000)))
    (check "each side may start with its own time" (list (game-clock-white g) (game-clock-black g)) '(60000 30000)))
  (let ((g (timed "increment" 999999999 999999999)))
    (check "times above the ceilings are clamped" (list (game-clock-white g) (game-tc-inc-ms g))
           (list *max-tc-base-ms* *max-tc-step-ms*)))
  (let* ((g (timed "increment" 60000 0)) (*game* g))
    (cmd-set-time-control g (obj "baseMs" :null))
    (check "a null base turns the clock off" (list (game-tc-base-ms g) (game-tc-method g)) '(nil "increment")))
  (check "an unknown method is refused"
         (handler-case (progn (timed "hourglass" 60000 0) nil) (protocol-error (e) (protocol-error-code e)))
         "bad_request")
  ;; Out of time against a side that could never mate is a draw.
  (flet ((flagged (fen side)
           (let ((g (timed "increment" 60000 0)))
             (setf (game-pos g) (pos-from-fen fen))
             (flag-fall g side)
             (list (game-status g) (game-winner g)))))
    (check "out of time against a king and knight: a draw" (flagged "4k3/7p/8/8/8/8/8/4KN2 w - - 0 1" -1)
           '("draw_timeout" nil))
    (check "out of time against a bare king: a draw" (flagged "4k3/7p/8/8/8/8/8/4K3 w - - 0 1" -1)
           '("draw_timeout" nil))
    (check "out of time against a pawn: a loss" (flagged "4k3/7p/8/8/8/8/8/4KN2 w - - 0 1" 1)
           '("timeout" "black"))
    (check "out of time against two knights: a loss" (flagged "4k3/7p/8/8/8/8/8/3NKN2 w - - 0 1" -1)
           '("timeout" "white")))
  ;; The engine's own thinking time.
  (check "with plenty of time the level's limit rules" (clock-budget 2000 60000 0 nil) 2000)
  (check "a thirtieth of the clock" (clock-budget 2000 6000 0 nil) 200)
  (check "plus half the increment" (clock-budget 2000 6000 1000 nil) 700)
  (check "never more than half of what is left" (clock-budget 2000 60 0 nil) 30)
  (check "but always something" (clock-budget 2000 0 0 nil) 10)
  (check "a delay may be used in full on top of that" (clock-budget 2000 60 3000 t) 1502)
  (let* ((g (timed "increment" 60000 0)) (*game* g))
    (play g "e2e4" 0)
    (check "no taking back in a timed game against the engine"
           (handler-case (progn (cmd-undo g) nil) (protocol-error (e) (protocol-error-code e)))
           "no_undo_timed")))

(let* ((g (make-game)) (*game* g) (*symbolic-cost-ms* 200))
  (check "without a clock Prolog is always asked" (symbolic-affordable-p g :play) t)
  (cmd-set-time-control g (obj "baseMs" 600000 "incrementMs" 0))
  (check "with ten minutes left it is asked" (symbolic-affordable-p g :play) t)
  (cmd-set-time-control g (obj "baseMs" 5000 "incrementMs" 0))
  (check "with five seconds left it is not: the engine moves on search alone" (symbolic-affordable-p g :play) nil)
  (check "analysis is never short of time" (symbolic-affordable-p g :analysis) t)
  (cmd-set-time-control g (obj "baseMs" 5000 "incrementMs" 2000))
  (check "an increment pays for it" (symbolic-affordable-p g :play) t)
  (check "and a move it was skipped for says so"
         (getf-string (symbolic-fields 1 nil t) "status") "skipped"))

(section "one person, both sides")
(let* ((g (make-game)) (*game* g))
  (cmd-new-game g (obj "mode" "local"))
  (check "the mode is taken" (game-mode g) "local")
  (check "nothing is searched when the game starts" (game-worker g) nil)
  (cmd-make-move g (obj "uci" "e2e4"))
  (cmd-make-move g (obj "uci" "e7e5"))
  (check "both sides are moved by hand" (mapcar (lambda (r) (getf r :by)) (game-records g)) '("human" "human"))
  (check "and still nothing is searched" (list (game-worker g) (game-thinking g)) '(nil nil))
  (check "analysis is refused while the game is on"
         (handler-case (progn (cmd-request-analysis g (obj)) nil) (protocol-error (e) (protocol-error-code e)))
         "not_in_this_mode")
  (cmd-undo g)
  (check "taking back takes back one move, not two" (length (game-records g)) 1)
  (cmd-resign g (obj))
  (check "the side to move resigns unless told otherwise" (list (game-status g) (game-winner g)) '("resigned" "white"))
  (cmd-new-game g (obj "mode" "local"))
  (cmd-resign g (obj "side" "black"))
  (check "either side may be named" (game-winner g) "white")
  (cmd-new-game g (obj "mode" "local"))
  (cmd-agree-draw g)
  (check "a draw may be agreed" (list (game-status g) (game-winner g)) '("draw_agreement" nil))
  (check "but not twice"
         (handler-case (progn (cmd-agree-draw g) nil) (protocol-error (e) (protocol-error-code e)))
         "game_over"))
(let* ((g (make-game)) (*game* g))
  (check "the engine does not agree draws"
         (handler-case (progn (cmd-agree-draw g) nil) (protocol-error (e) (protocol-error-code e)))
         "not_in_this_mode")
  (setf (game-human-color g) "black")
  (cmd-resign g (obj "side" "white"))
  (check "against the engine only the human resigns, whatever is asked" (game-winner g) "white"))

(section "Chess960")
;; Reference counts for Chess960 positions, as published with the perft suite
;; that Chess960 engines are checked against (the "fischer.epd" set used by
;; Ethereal and others; see https://www.chessprogramming.org/Chess960_Perft_Results).
;; The same counts were reproduced to depth 4 by a separate counter written
;; from the rules in Python, sharing no code with this engine.
(defparameter *perft-960*
  '(("bqnb1rkr/pp3ppp/3ppn2/2p5/5P2/P2P4/NPP1P1PP/BQ1BNRKR w HFhf - 2 9" (21 528 12189 326672))
    ("2nnrbkr/p1qppppp/8/1ppb4/6PP/3PP3/PPP2P2/BQNNRBKR w HEhe - 1 9" (21 807 18002 667366))
    ("b1q1rrkb/pppppppp/3nn3/8/P7/1PPP4/4PPPP/BQNNRKRB w GE - 1 9" (20 479 10471 273318))
    ("qbbnnrkr/2pp2pp/p7/1p2pp2/8/P3PP2/1PPP1KPP/QBBNNR1R w hf - 0 9" (22 593 13440 382958))
    ("1nbbnrkr/p1p1ppp1/3p4/1p3P1p/3Pq2P/8/PPP1P1P1/QNBBNRKR w HFhf - 0 9" (28 1120 31058 1171749))
    ("qnbnr1kr/ppp1b1pp/4p3/3p1p2/8/2NPP3/PPP1BPPP/QNB1R1KR w HEhe - 1 9" (29 899 26578 824055))))
(loop for (fen counts) in *perft-960*
      for i from 1
      do (let ((p (pos-from-fen fen)))
           (check (format nil "reference position ~D: move counts to depth 4" i)
                  (loop for depth from 1 to 4 collect (perft p depth)) counts)
           (check (format nil "reference position ~D: the hash kept in step matches one worked out afresh" i)
                  (hash-consistent-p p 3) t)
           (check (format nil "reference position ~D: written back as it was read" i) (pos-to-fen p) fen)))

(flet ((ucis (fen) (mapcar #'move-uci (legal-moves (pos-from-fen fen))))
       (after (fen uci)
         (let* ((p (pos-from-fen fen)) (m (parse-uci-move p uci)))
           (and m (make-move p m) (pos-to-fen p))))
       (undone (fen uci)
         (let* ((p (pos-from-fen fen)) (m (parse-uci-move p uci)) (hash (pos-hash p)))
           (make-move p m)
           (let ((made (= (pos-hash p) (compute-hash p))))
             (unmake-move p)
             (list made (pos-to-fen p) (= (pos-hash p) hash))))))
  ;; A castle is written as the king's square and then the rook's.
  (check "castling with a king that does not move" (after "4k3/8/8/8/8/8/8/6KR w H - 0 1" "g1h1")
         "4k3/8/8/8/8/8/8/5RK1 b - - 1 1")
  (check "and taking it back" (undone "4k3/8/8/8/8/8/8/6KR w H - 0 1" "g1h1")
         '(t "4k3/8/8/8/8/8/8/6KR w H - 0 1" t))
  (check "castling with a rook that does not move" (after "4k3/8/8/8/8/8/8/3RK3 w D - 0 1" "e1d1")
         "4k3/8/8/8/8/8/8/2KR4 b - - 1 1")
  (check "and taking it back" (undone "4k3/8/8/8/8/8/8/3RK3 w D - 0 1" "e1d1")
         '(t "4k3/8/8/8/8/8/8/3RK3 w D - 0 1" t))
  (check "castling where king and rook change places" (after "4k3/8/8/8/8/8/8/5KR1 w G - 0 1" "f1g1")
         "4k3/8/8/8/8/8/8/5RK1 b - - 1 1")
  (check "and taking it back" (undone "4k3/8/8/8/8/8/8/5KR1 w G - 0 1" "f1g1")
         '(t "4k3/8/8/8/8/8/8/5KR1 w G - 0 1" t))
  (check "black castles the same way" (after "1rk5/8/8/8/8/8/8/4K3 b b - 0 1" "c8b8")
         "2kr4/8/8/8/8/8/8/4K3 w - - 1 2")
  (let ((moves (ucis "4k3/8/8/8/8/8/8/5K1R w H - 0 1")))
    (check "a castle and a king step to the same square are two different moves"
           (list (and (member "f1h1" moves :test #'string=) t) (and (member "f1g1" moves :test #'string=) t))
           '(t t))
    (check "and they lead to different positions"
           (list (after "4k3/8/8/8/8/8/8/5K1R w H - 0 1" "f1h1") (after "4k3/8/8/8/8/8/8/5K1R w H - 0 1" "f1g1"))
           '("4k3/8/8/8/8/8/8/5RK1 b - - 1 1" "4k3/8/8/8/8/8/8/6KR b - - 1 1")))
  (flet ((castles (fen) (remove-if-not (lambda (m) (move-castle-p m)) (legal-moves (pos-from-fen fen)))))
    (check "the king may not cross an attacked square" (castles "3rk3/8/8/8/8/8/8/1K5R w H - 0 1") nil)
    (check "the king may not castle out of check, even if the rook would block it"
           (castles "4k3/8/8/8/8/8/8/r5KR w H - 0 1") nil)
    (check "nor land on a square the rook was shielding" (castles "4k3/8/8/8/8/8/8/rR2K3 w B - 0 1") nil)
    (check "a piece between them stops it" (castles "4k3/8/8/8/8/8/8/1K2N2R w H - 0 1") nil)
    (check "a piece where the rook is to land stops it" (castles "4k3/8/8/8/8/8/8/1K3N1R w H - 0 1") nil)
    (check "the rook may be attacked, and may cross an attacked square"
           (length (castles "1r2k2r/8/8/8/8/8/8/R4K1R w HA - 0 1")) 2))
  (check "moving the rook gives up that side" (after "4k3/8/8/8/8/8/8/1R3K1R w HB - 0 1" "h1h2")
         "4k3/8/8/8/8/8/7R/1R3K2 b B - 1 1")
  (check "moving the king gives up both" (after "4k3/8/8/8/8/8/8/1R3K1R w HB - 0 1" "f1f2")
         "4k3/8/8/8/8/8/5K2/1R5R b - - 1 1")
  (check "losing the rook gives up that side" (after "4k2r/8/8/8/8/8/8/1R3K1R b HBh - 0 1" "h8h1")
         "4k3/8/8/8/8/8/8/1R3K1r w B - 0 2")
  (check "castling is written O-O and O-O-O whatever the squares"
         (let ((p (pos-from-fen "4k3/8/8/8/8/8/8/1R3K1R w HB - 0 1")))
           (list (move-san p (parse-uci-move p "f1h1")) (move-san p (parse-uci-move p "f1b1"))))
         '("O-O" "O-O-O"))
  ;; The two ways of writing the rights.
  (check "file letters for corner rooks are the standard game" (pos-to-fen (pos-from-fen "r3k2r/8/8/8/8/8/8/R3K2R w HAha - 0 1"))
         "r3k2r/8/8/8/8/8/8/R3K2R w KQkq - 0 1")
  (check "K and Q mean the outermost rook when the game is Chess960"
         (pos-to-fen (pos-from-fen "1r3kr1/8/8/8/8/8/8/1R3KR1 w KQkq - 0 1" :chess960 t))
         "1r3kr1/8/8/8/8/8/8/1R3KR1 w GBgb - 0 1")
  (check "and nothing at all when it is not" (remove-if-not #'move-castle-p (legal-moves (pos-from-fen "1r3kr1/8/8/8/8/8/8/1R3KR1 w KQkq - 0 1")))
         nil))

;; The 960 start positions.
(let ((ranks (loop for n from 0 to 959 collect (chess960-back-rank n))))
  (check "960 different back ranks" (length (remove-duplicates ranks :test #'string=)) 960)
  (check "every one has its bishops on opposite colours"
         (every (lambda (r) (oddp (+ (position #\B r) (position #\B r :from-end t)))) ranks) t)
  (check "every one has its king between its rooks"
         (every (lambda (r) (< (position #\R r) (position #\K r) (position #\R r :from-end t))) ranks) t)
  (check "every one has the right pieces" (every (lambda (r) (string= (sort (copy-seq r) #'char<) "BBKNNQRR")) ranks) t)
  (check "position 0" (first ranks) "BBQNNRKR")
  (check "position 959" (nth 959 ranks) "RKRNNQBB")
  (check "position 518 is the standard game" (chess960-start-fen 518) +start-fen+)
  (check "a start position names its rooks by file" (chess960-start-fen 0)
         "bbqnnrkr/pppppppp/8/8/8/8/PPPPPPPP/BBQNNRKR w HFhf - 0 1")
  (check "every start position reads back as written"
         (loop for n from 0 to 959
               always (let ((fen (chess960-start-fen n))) (string= (pos-to-fen (pos-from-fen fen)) fen)))
         t)
  ;; With the king on f1 and a rook on g1, or the king on d1 and a rook on c1, the two simply change places, so it can be done at once: 90 positions and 72.
  (check "some start positions allow castling on the first move"
         (count-if (lambda (n) (some #'move-castle-p (legal-moves (pos-from-fen (chess960-start-fen n)))))
                   (loop for n from 0 to 959 collect n))
         (count-if (lambda (r) (or (string= (subseq r 5 7) "KR") (string= (subseq r 2 4) "RK")))
                   (loop for n from 0 to 959 collect (chess960-back-rank n))))
  (check "which is 162 of them"
         (count-if (lambda (n) (some #'move-castle-p (legal-moves (pos-from-fen (chess960-start-fen n)))))
                   (loop for n from 0 to 959 collect n))
         162))

;; The game, the notation other programs use, and games read from text.
(let* ((g (make-game)) (*game* g))
  (cmd-new-game g (obj "mode" "local" "variant" "chess960" "startPosition" 0))
  (check "a Chess960 game is dealt the position asked for"
         (list (game-variant g) (game-start-number g) (pos-to-fen (game-pos g)))
         '("chess960" 0 "bbqnnrkr/pppppppp/8/8/8/8/PPPPPPPP/BBQNNRKR w HFhf - 0 1"))
  (cmd-new-game g (obj "mode" "local" "variant" "chess960"))
  (check "or one at random" (and (<= 0 (game-start-number g) 959)
                                 (string= (pos-to-fen (game-pos g)) (chess960-start-fen (game-start-number g))))
         t)
  (check "a number that is not a position is refused"
         (handler-case (progn (cmd-new-game g (obj "variant" "chess960" "startPosition" 960)) nil)
           (protocol-error (e) (protocol-error-code e)))
         "bad_request")
  (cmd-new-game g (obj "mode" "local"))
  (check "a new game without a variant is the standard game" (list (game-variant g) (game-start-number g)) '("standard" nil))
  (cmd-new-game g (obj "mode" "local" "variant" "chess960" "fen" "4k3/8/8/8/8/8/8/5K1R w K - 0 1"))
  (let* ((p (game-pos g))
         (legal (legal-moves p))
         (castle (find-if #'move-castle-p legal))
         (object (move-object p castle legal)))
    (check "a castle is offered as king then rook, with where both end up"
           (list (jget object "uci") (jget object "from") (jget object "to")
                 (jget (jget object "castle") "kingTo") (jget (jget object "castle") "rookFrom")
                 (jget (jget object "castle") "rookTo"))
           '("f1h1" "f1" "h1" "g1" "h1" "f1"))
    (check "an ordinary move has no castle" (jget (move-object p (find-if-not #'move-castle-p legal) legal) "castle") :null)
    (cmd-make-move g (obj "uci" "f1h1"))
    (check "and played by that name" (list (getf (first (game-records g)) :san) (getf (first (game-records g)) :captured)) '("O-O" 0))))
(let ((p (pos-from-fen +start-fen+)))
  (dolist (uci '("e2e4" "e7e5" "g1f3" "g8f6" "f1c4" "f8c5")) (make-move p (parse-uci-move p uci)))
  (let ((castle (find-if #'move-castle-p (legal-moves p))))
    (check "the standard castle is still e1g1" (move-uci castle) "e1g1")
    (check "and e1h1 to a Chess960 program" (move-uci-960 p castle) "e1h1")
    (check "which is read back the same way" (parse-uci-move-960 p "e1h1") castle)))
(check "a position command in Chess960 mode"
       (let ((p (uci-position '("fen" "4k3/8/8/8/8/8/8/5K1R" "w" "K" "-" "0" "1" "moves" "f1h1") t)))
         (and p (pos-to-fen p)))
       "4k3/8/8/8/8/8/8/5RK1 b - - 1 1")
(flet ((game-text (variant)
         (format nil "~@[[Variant \"~A\"]~%~][SetUp \"1\"]~%[FEN \"4k3/pppppppp/8/8/8/8/PPPPPPPP/5K1R w K - 0 1\"]~%~%1. O-O e6 *" variant)))
  (let ((read (read-pgn-game (game-text "Chess960"))))
    (check "a Chess960 game is read from its tags" (list (getf read :error) (getf read :sans)) '(nil ("O-O" "e6")))
    (check "castling in it puts king and rook on g and f"
           (let ((p (copy-position (getf read :start))))
             (dolist (m (getf read :moves)) (make-move p m))
             (pos-to-fen p))
           "4k3/pppp1ppp/4p3/8/8/8/PPPPPPPP/5RK1 w - - 0 2"))
  (check "the same text without the tag is the standard game, where that king cannot castle"
         (first (getf (read-pgn-game (game-text nil)) :error)) 1))

(section "unplayable positions are refused")
(flet ((refusal (fen)
         (handler-case (progn (pos-from-fen fen) nil)
           (error (e) (princ-to-string e)))))
  (check "a white pawn on its last rank, white to move"
         (refusal "P3k3/8/8/8/8/8/8/4K3 w - - 0 1") "A pawn cannot stand on a8.")
  (check "a black pawn on its last rank, black to move"
         (refusal "4k3/8/8/8/8/8/8/p3K3 b - - 0 1") "A pawn cannot stand on a1.")
  (check "a pawn on its own first rank"
         (refusal "4k3/8/8/8/8/8/8/4KP2 w - - 0 1") "A pawn cannot stand on f1.")
  (check "two white kings"
         (refusal "4k3/8/8/8/8/8/8/K3K3 w - - 0 1") "White must have exactly one king.")
  (check "two black kings"
         (refusal "k3k3/8/8/8/8/8/8/4K3 b - - 0 1") "Black must have exactly one king.")
  (check "no king at all is still refused as before"
         (and (refusal "8/8/8/8/8/8/8/4K3 w - - 0 1") t) t)
  (check "a dozen queens"
         (refusal "QQQQQQQQ/QQQQ4/8/8/8/8/8/4K2k w - - 0 1")
         "White has more pieces than a game can produce.")
  (check "nine pawns"
         (refusal "4k3/8/8/8/8/p7/pppppppp/4K3 b - - 0 1")
         "Black has more pieces than a game can produce.")
  (check "a third knight with all eight pawns still on the board"
         (refusal "4k3/8/8/8/8/8/PPPPPPPP/1NN1K1N1 w - - 0 1")
         "White has more pieces than a game can produce.")
  (check "nine queens and no pawns: eight promotions, so it may stand"
         (refusal "QQQQQQQQ/Q7/8/8/8/8/8/4K2k w - - 0 1") nil)
  (check "two extra queens for two missing pawns may stand"
         (refusal "4k3/8/8/8/8/8/PPPPPP2/QQQ1K3 w - - 0 1") nil)
  (check "an en-passant square with no pawn in front of it"
         (refusal "4k3/8/8/8/8/8/3P4/4K3 b - e3 0 1") "No pawn can be taken en passant on e3.")
  (check "an en-passant square of the wrong colour's pawn"
         (refusal "4k3/8/8/3Pp3/8/8/8/4K3 w - e4 0 1") "No pawn can be taken en passant on e4.")
  (check "an en-passant square that is occupied"
         (refusal "4k3/8/4n3/3Pp3/8/8/8/4K3 w - e6 0 1") "No pawn can be taken en passant on e6.")
  (check "an en-passant square whose square behind is occupied"
         (refusal "4k3/4n3/8/3Pp3/8/8/8/4K3 w - e6 0 1") "No pawn can be taken en passant on e6.")
  (check "an en-passant square on the edge of the board"
         (refusal "4k3/8/8/8/8/8/8/4K3 w - e8 0 1") "No pawn can be taken en passant on e8.")
  (check "a true en-passant square is read"
         (pos-to-fen (pos-from-fen "4k3/8/8/3Pp3/8/8/8/4K3 w - e6 0 2"))
         "4k3/8/8/3Pp3/8/8/8/4K3 w - e6 0 2")
  (check "and taking there keeps the hash in step"
         (hash-consistent-p (pos-from-fen "4k3/8/8/3Pp3/8/8/8/4K3 w - e6 0 2") 3) t))
(let* ((g (make-game)) (*game* g))
  (check "a client's unplayable position is a bad_fen error"
         (handler-case (progn (cmd-new-game g (obj "mode" "local" "fen" "P3k3/8/8/8/8/8/8/4K3 w - - 0 1")) nil)
           (protocol-error (e) (list (protocol-error-code e) (protocol-error-message e))))
         '("bad_fen" "A pawn cannot stand on a8."))
  (check "the level message names every level"
         (handler-case (progn (cmd-set-level g (obj "level" "grandmaster")) nil)
           (protocol-error (e) (protocol-error-message e)))
         "level must be novice, casual, club or expert."))

(section "json and websocket primitives")
(check "json round trip"
       (json-encode (json-decode "{\"a\":[1,2,{\"b\":null}],\"c\":\"x\\ny\",\"d\":true,\"e\":-3}"))
       "{\"a\":[1,2,{\"b\":null}],\"c\":\"x\\ny\",\"d\":true,\"e\":-3}")
(check "json empty containers" (json-encode (obj "a" '() "b" (obj))) "{\"a\":[],\"b\":{}}")
(check "RFC 6455 accept key" (ws-accept-key "dGhlIHNhbXBsZSBub25jZQ==")
       "s3pPLMBiTxaQ9kYGzzhZRbK+xOo=")
(check "sha1 of empty input"
       (format nil "~{~2,'0x~}" (coerce (sha1 (make-array 0 :element-type '(unsigned-byte 8))) 'list))
       "DA39A3EE5E6B4B0D3255BFEF95601890AFD80709")

(format t "~&~%~D checks, ~D failure~:P~%" *checks* *failures*)
(sb-ext:exit :code (if (zerop *failures*) 0 1))
