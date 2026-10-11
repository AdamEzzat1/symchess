;;;; movegen.lisp -- pseudo-legal move generation, legality filter, perft.

(in-package :symchess)

(deftype move-array () '(simple-array fixnum (256)))

(defun make-move-array ()
  (make-array 256 :element-type 'fixnum :initial-element 0))

(declaim (inline castle-path-clear-p))
(defun castle-path-clear-p (b king-from king-to rook-from rook-to)
  "Every square the king or the rook passes over or lands on is empty, the
two of them aside. On one rank that is every square between the leftmost and
the rightmost of the four."
  (declare (type board-array b) (type fixnum king-from king-to rook-from rook-to))
  (loop for sq from (min king-from king-to rook-from rook-to)
          to (max king-from king-to rook-from rook-to)
        always (or (= sq king-from) (= sq rook-from) (zerop (aref b sq)))))

(defun castle-path-safe-p (p king-from king-to enemy)
  "The king is not in check where it stands, and crosses no attacked square.
The square it lands on is tested by MAKE-MOVE once the rook has moved, which
is what catches an attack the rook was shielding it from."
  (declare (type pos p) (type fixnum king-from king-to enemy))
  (let ((step (cond ((> king-to king-from) 1) ((< king-to king-from) -1) (t 0))))
    (loop for sq = king-from then (+ sq step)
          do (when (square-attacked-p p sq enemy) (return nil))
             (when (or (zerop step) (= (+ sq step) king-to)) (return t)))))

(defun generate-moves (p moves &optional captures-only)
  "Fill MOVES with pseudo-legal moves for the side to move and return how many.
With CAPTURES-ONLY, generate only captures and promotions (for quiescence)."
  (declare (type pos p) (type move-array moves))
  (let* ((b (pos-board p))
         (side (pos-side p))
         (n 0)
         (fwd (* 16 side))
         (start-rank (if (= side 1) 1 6))
         (promo-rank (if (= side 1) 7 0))
         (ep (pos-ep p)))
    (declare (type fixnum n))
    (flet ((add (m) (setf (aref moves n) m) (incf n)))
      (declare (inline add))
      (dotimes (sq 128)
        (when (on-board-p sq)
          (let ((piece (aref b sq)))
            (when (and (/= piece 0) (= (signum piece) side))
              (let ((kind (abs piece)))
                (cond
                  ;; ---- pawns
                  ((= kind +pawn+)
                   (let ((to (+ sq fwd)))
                     (when (zerop (aref b to))
                       (cond ((= (sq-rank to) promo-rank)
                              (loop for promo from +queen+ downto +knight+
                                    do (add (make-move-code sq to :promo promo))))
                             ((not captures-only)
                              (add (make-move-code sq to))
                              (when (and (= (sq-rank sq) start-rank)
                                         (zerop (aref b (+ to fwd))))
                                (add (make-move-code sq (+ to fwd) :double t)))))))
                   (dolist (d '(15 17))
                     (let ((to (+ sq (* side d))))
                       (when (on-board-p to)
                         (let ((target (aref b to)))
                           (cond ((and (/= target 0) (/= (signum target) side))
                                  (if (= (sq-rank to) promo-rank)
                                      (loop for promo from +queen+ downto +knight+
                                            do (add (make-move-code sq to :promo promo
                                                                          :capture t)))
                                      (add (make-move-code sq to :capture t))))
                                 ((= to ep)
                                  (add (make-move-code sq to :capture t :ep t)))))))))
                  ;; ---- knights and kings
                  ((or (= kind +knight+) (= kind +king+))
                   (let ((offsets (if (= kind +knight+) **knight-offsets** **king-offsets**)))
                     (dotimes (i 8)
                       (let ((to (+ sq (aref offsets i))))
                         (when (and (>= to 0) (on-board-p to))
                           (let ((target (aref b to)))
                             (cond ((zerop target)
                                    (unless captures-only (add (make-move-code sq to))))
                                   ((/= (signum target) side)
                                    (add (make-move-code sq to :capture t)))))))))
                   (when (and (= kind +king+) (not captures-only))
                     ;; The king must be where it began, and so must the rook.
                     ;; The king lands on the g or c file and the rook on f or
                     ;; d, wherever they began: standard chess is the case
                     ;; where that is e, h and a.
                     (let ((rights (pos-castling p))
                           (enemy (- side))
                           (rooks (pos-castle-rooks p))
                           (frc (pos-frc p)))
                       (flet ((try (bit index king-to rook-to)
                                (when (logtest rights bit)
                                  (let ((rook-from (aref rooks index)))
                                    (when (and (= (aref b rook-from) (* side +rook+))
                                               (castle-path-clear-p b sq king-to rook-from rook-to)
                                               (castle-path-safe-p p sq king-to enemy))
                                      (add (make-move-code sq king-to
                                                           :castle t
                                                           :rook-file (and frc (sq-file rook-from)))))))))
                         (if (= side 1)
                             (when (= sq (pos-castle-wking p))
                               (try 1 0 6 5)
                               (try 2 1 2 3))
                             (when (= sq (pos-castle-bking p))
                               (try 4 2 118 117)
                               (try 8 3 114 115)))))))
                  ;; ---- sliders
                  (t
                   (flet ((slide (offsets)
                            (declare (type (simple-array fixnum (*)) offsets))
                            (dotimes (i 4)
                              (let ((d (aref offsets i)))
                                (loop for to = (+ sq d) then (+ to d)
                                      while (and (>= to 0) (on-board-p to))
                                      do (let ((target (aref b to)))
                                           (cond ((zerop target)
                                                  (unless captures-only
                                                    (add (make-move-code sq to))))
                                                 (t
                                                  (when (/= (signum target) side)
                                                    (add (make-move-code sq to :capture t)))
                                                  (return)))))))))
                     (when (or (= kind +bishop+) (= kind +queen+)) (slide **bishop-offsets**))
                     (when (or (= kind +rook+) (= kind +queen+)) (slide **rook-offsets**)))))))))))
    n))

(defun legal-moves (p)
  "List of legal moves in generation order."
  (let* ((moves (make-move-array))
         (n (generate-moves p moves))
         (legal '()))
    (dotimes (i n)
      (let ((m (aref moves i)))
        (when (make-move p m)
          (unmake-move p)
          (push m legal))))
    (nreverse legal)))

(defun has-legal-move-p (p)
  (let* ((moves (make-move-array))
         (n (generate-moves p moves)))
    (dotimes (i n nil)
      (when (make-move p (aref moves i))
        (unmake-move p)
        (return t)))))

(defun perft (p depth)
  "Count leaf nodes of the legal move tree: the standard movegen correctness test."
  (if (zerop depth)
      1
      (let* ((moves (make-move-array))
             (n (generate-moves p moves))
             (total 0))
        (dotimes (i n total)
          (when (make-move p (aref moves i))
            (incf total (perft p (1- depth)))
            (unmake-move p))))))

(defun insufficient-material-p (p)
  "K vs K, or K+minor vs K."
  (let ((minors 0) (b (pos-board p)))
    (dotimes (sq 128 (<= minors 1))
      (when (on-board-p sq)
        (let ((kind (abs (aref b sq))))
          (cond ((or (= kind +pawn+) (= kind +rook+) (= kind +queen+)) (return nil))
                ((or (= kind +knight+) (= kind +bishop+)) (incf minors))))))))
