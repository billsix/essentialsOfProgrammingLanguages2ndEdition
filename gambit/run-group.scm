;;; gambit/run-group.scm -- run one group of the book's code and exit.
;;;
;;;     EOPL_GROUP=test3-5 gsi gambit/run-group.scm          (from the repository root)
;;;     EOPL_GROUP=load:2-3-2.scm,2-3-4.scm gsi gambit/run-group.scm
;;;
;;; The group comes in an environment variable because gsi takes every further
;;; command-line argument as a file to load.
;;;
;;; The same groups as chez/run-group.scm: a name beginning test is a procedure
;;; of all-tests.scm, and load:FILE[,FILE...] only loads those files,
;;; in order. An error ends the script with a failing status.

;; Gambit's own load, for this repository's init file; the init file then
;; binds load to a procedure that keeps macros (see gambit/init.scm).
(load "gambit/init.scm")
(load (string-append eopl-tree:tests-folder "all-tests.scm"))
;; The groups this repository adds; the authors' tree has none.
(if (not (string=? eopl-tree:tests-folder ""))
    (load (string-append eopl-tree:tests-folder "added-groups.scm")))

(define run-group:load-prefix "load:")

;; "a.scm,b.scm" -> ("a.scm" "b.scm")
(define run-group:split-at-commas
  (lambda (string)
    (let loop ((characters (string->list string)) (current '()) (parts '()))
      (cond
        ((null? characters)
         (reverse (cons (list->string (reverse current)) parts)))
        ((char=? (car characters) #\,)
         (loop (cdr characters) '() (cons (list->string (reverse current)) parts)))
        (else
         (loop (cdr characters) (cons (car characters) current) parts))))))

(let ((group (getenv "EOPL_GROUP" #f)))
  (if (not group)
      (begin
        (display "usage: EOPL_GROUP=<group> gsi gambit/run-group.scm")
        (newline)
        (exit 2)))
  (let* ((prefix-length (string-length run-group:load-prefix)))
    (if (and (> (string-length group) prefix-length)
             (string=? (substring group 0 prefix-length) run-group:load-prefix))
        (for-each load
          (run-group:split-at-commas
            (substring group prefix-length (string-length group))))
        ((eval (string->symbol group))))))
