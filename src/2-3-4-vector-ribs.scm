(let ((time-stamp "Time-stamp: <2001-02-24 11:31:02 dfried>"))
  (eopl:printf "2-3-4-vector-ribs.scm ~a~%" (substring time-stamp 13 29)))

;;; environments as a list of ribs; a rib is a pair of a list of
;;; symbols and a vector of values.  needs list-find-position from
;;; 2-3-2.scm.

(define empty-env
  (lambda ()
    '()))

(define extend-env
  (lambda (syms vals env)
    (cons (cons syms (list->vector vals)) env)))

(define apply-env
  (lambda (env sym)
    (if (null? env)
      (eopl:error 'apply-env "No binding for ~s" sym)
      (let ((syms (car (car env)))
            (vals (cdr (car env)));\new1
            (env (cdr env)))
        (let ((pos (rib-find-position sym syms)))
          (if (number? pos)
            (vector-ref vals pos);\new1
            (apply-env env sym)))))))

(define rib-find-position list-find-position)
