;;; check.scm -- compare the value of a Scheme expression with an expected value.
;;;
;;; The book's harness tests a program of one of the book's languages: a
;;; string, run by a chapter's interpreter. The chapter 1 and 2 files, and the
;;; harness itself, define Scheme procedures, so their tests are Scheme
;;; expressions. check prints what the harness prints for a test (a "test:"
;;; line, the expected and the actual value, and "correct" or "incorrect" on a
;;; line of its own), so the same report counts both kinds.
;;;
;;;     (check 'name expected (lambda () expression))
;;;
;;; The expression is in a procedure so that an error it reports through
;;; eopl:error is caught, as the harness catches one: the actual value is then
;;; the symbol error. Values are compared with equal?.

(define check:failed '())

(define check
  (lambda (name expected thunk)
    (eopl:printf "test: ~a~%" name)
    (let ((actual
            (safely-run-experiment-on-program
              (lambda (ignored) (thunk)) #f 'error)))
      (eopl:printf "correct outcome: ~s~%" expected)
      (eopl:printf "actual outcome:  ~s~%" actual)
      (if (equal? actual expected)
          (eopl:printf "correct~%~%")
          (begin
            (eopl:printf "incorrect~%~%")
            (set! check:failed (cons name check:failed)))))))

;; The last line of a group of checks, in the harness's words.
(define check:report
  (lambda ()
    (if (null? check:failed)
        (eopl:printf "no bugs found~%")
        (eopl:printf "incorrect answers on tests: ~a~%" (reverse check:failed)))))
