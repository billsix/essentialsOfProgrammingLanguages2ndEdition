(let ((time-stamp "Time-stamp: <2001-02-24 11:31:02 dfried>"))
  (eopl:printf "2-3-4-lexical.scm ~a~%" (substring time-stamp 13 29)))

;;; environments as a list of vectors of values, with no symbols: a
;;; variable is found by its lexical address, a depth and a position.

(define empty-env
  (lambda ()
    '()))

(define extend-env
  (lambda (syms vals env)
    (cons (list->vector vals) env)))

(define apply-env-lexical
  (lambda (env depth position)
    (if (null? env)
      (eopl:error 'apply-env-lexical
        "No binding for depth = ~s position = ~s"
        depth position)
      (if (zero? depth)
        (vector-ref (car env) position)
        (apply-env-lexical (cdr env) (- depth 1) position)))))
