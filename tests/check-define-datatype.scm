;;; check-define-datatype.scm -- the examples define-datatype.scm carries for
;;; itself: five uses of define-datatype and cases that must give a value, then
;;; eighteen misuses that must each be refused.
;;;
;;; define-datatype:do-all-tests applies a procedure to each example in turn,
;;; and define-datatype:tester evaluates one, returning #t for a value and #f
;;; when define-datatype reported an error. Some misuses are refused by the
;;; Scheme system instead (an unbound variable, a call of something that is
;;; not a procedure); host:value-or-error, from this repository's init files,
;;; turns that into the symbol error. The examples leave the registry of
;;; datatypes changed, so the group has a process of its own.

(define check-define-datatype:position 0)

(define-datatype:do-all-tests
  (lambda (example)
    (set! check-define-datatype:position
      (+ check-define-datatype:position 1))
    (let ((position check-define-datatype:position))
      (check
        (string->symbol
          (string-append
            (if (<= position 5) "example-gives-a-value-" "misuse-is-refused-")
            (number->string position)))
        (if (<= position 5) 'value 'refused)
        (lambda ()
          (let ((outcome
                  (host:value-or-error
                    (lambda () (define-datatype:tester example)))))
            (if (eq? outcome #t) 'value 'refused)))))))
