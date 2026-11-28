;;; chez/run-group.scm -- run one group of the book's code and exit.
;;;
;;;     scheme --script chez/run-group.scm test3-5          (from the repository root)
;;;     scheme --script chez/run-group.scm load:2-unify.scm
;;;     scheme --script chez/run-group.scm load:2-3-2.scm,2-3-4.scm
;;;
;;; A group named test... is one of the procedures all-tests.scm
;;; defines (test3-5, test4-2, test6, ...): it loads its chapter files and runs
;;; their tests. A group named load:FILE[,FILE...] only loads those files, in
;;; order, for the files of the book that all-tests.scm does not cover. An error while loading or
;;; running ends the script with a failing status; wrong answers are printed by
;;; the book's test harness, which chez/init.scm sets to keep going after the
;;; first one.

(load "chez/init.scm")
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

(let ((arguments (command-line-arguments)))
  (if (not (= (length arguments) 1))
      (begin
        (display "usage: scheme --script chez/run-group.scm <group>")
        (newline)
        (exit 2)))
  (let* ((group (car arguments))
         (prefix-length (string-length run-group:load-prefix)))
    (if (and (> (string-length group) prefix-length)
             (string=? (substring group 0 prefix-length) run-group:load-prefix))
        (for-each load
          (run-group:split-at-commas
            (substring group prefix-length (string-length group))))
        ((top-level-value (string->symbol group))))))
