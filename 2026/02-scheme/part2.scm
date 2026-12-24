(define c2i 
  (lambda (c)
    (case c 
      ((#\r) 0)
      ((#\o) 1)
      ((#\y) 2)
      ((#\g) 3)
      ((#\b) 4)
      ((#\v) 5)
      (else (error "Unexpected character" c)))))

(define dist
  (lambda (src dst)
    (if (< src dst)
      (- dst src)
      (- (+ dst 6) src))))

; The largest distance possible is between two points of the same color, so we
; sort the input.
; Otherwise we want to rearrange the colors in the reverse order of how they are
; traversed to maximize the distance to the next point.
(define order
  (lambda (c)
    (case c 
      ((#\r) 6)
      ((#\o) 1)
      ((#\y) 2)
      ((#\g) 3)
      ((#\b) 4)
      ((#\v) 5)
      (else 0))))

(define compare-colors
  (lambda (a b)
    (> (order a) (order b))))

(define sort-colors
  (lambda (route)
    (sort route compare-colors)))

(define head
  (lambda (s)
    (string-ref s 0)))

(define tail
  (lambda (s)
    (substring s 1 (string-length s))))

; This is mostly the same, except that we get the next character from a string
; instead of stdin.
(define calc-cum-dist
  (lambda (prev remaining cum-dist)
    (if (= 0 (string-length remaining))
      cum-dist
      (let ((next (head remaining)))
	(calc-cum-dist next (tail remaining) (+ cum-dist (dist (c2i prev) (c2i next))))))))

(begin
  (define res
    (let ((route (read-line)))
      (let ((sorted (sort-colors route)))
	(calc-cum-dist #\r sorted 0))))
  (display res)
  (newline))
