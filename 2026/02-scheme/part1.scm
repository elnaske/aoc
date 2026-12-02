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


; Read from stdin one character at a time and compute the total distance.
; This is essentially a left fold that applies dist over the characters.
(define calc-cum-dist
  (lambda (prev cum-dist)
    (let ((next (read-char)))
      (cond
	((eof-object? next) cum-dist)
	((char=? next #\newline) cum-dist)
	(else
	  (calc-cum-dist next (+ cum-dist (dist (c2i prev) (c2i next)))))))))

(begin
  (display (calc-cum-dist #\r 0))
  (newline))
