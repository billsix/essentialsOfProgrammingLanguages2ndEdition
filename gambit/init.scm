;;; gambit/init.scm -- load the book's infrastructure into Gambit Scheme.
;;;
;;; Start Gambit in the repository's root and load this file; it leaves the
;;; current directory at upstream/, where the book's files load each other by
;;; relative name:
;;;
;;;     gsi gambit/init.scm -          ; then, at the prompt: (load "3-5.scm") (run-all)
;;;
;;; The authors ship no init file for Gambit. This one does what their
;;; upstream/chez-init.scm does, and supplies the one thing Gambit does
;;; differently from the systems they tested.

(current-directory "upstream")

;;; 1. Macros must outlive the file that defines them.
;;;
;;; The book defines define-datatype and cases in define-datatype.scm and uses
;;; them in every chapter file, bringing each file in with load. Gambit's load
;;; keeps a file's macro definitions to that file. Evaluating a file's forms
;;; one at a time at top level, as typing them at the prompt would, makes its
;;; macros global. load is then bound to that procedure, so the loads the
;;; book's own files perform (6-top.scm, all-tests.scm) go through it too.

(define gambit-init:load-forms
  (lambda (file)
    (call-with-input-file file
      (lambda (port)
        (let loop ()
          (let ((form (read port)))
            (if (not (eof-object? form))
                (begin
                  (eval form)
                  (loop)))))))))

(set! load gambit-init:load-forms)

;;; 2. What every init file of the book does: load the infrastructure and point
;;; the pretty-printers at the system's own.

(load "r5rs.scm")

(set! sllgen:pretty-print pp)
(set! eopl:pretty-print pp)
(set! define-datatype:pretty-print pp)

(load "sllgen.scm")
(load "define-datatype.scm")
(load "test-harness.scm")
(load "test-suite.scm")

;;; 3. Batch behaviour, as in chez/init.scm: record every wrong answer and go
;;; on, and make an eopl:error raised outside a test a Gambit error.

(set! stop-after-first? #f)

(set! eopl:error-stop
  (lambda ()
    (error "eopl:error-stop: the book's code reported an error outside a test")))
