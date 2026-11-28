;;; gambit/init.scm -- load the book's infrastructure into Gambit Scheme.
;;;
;;; Start Gambit in the repository's root and load this file; it leaves the
;;; current directory at the folder of the chapter files, which load each other
;;; by relative name:
;;;
;;;     gsi gambit/init.scm -          ; then, at the prompt: (load "3-5.scm") (run-all)
;;;
;;; The authors ship no init file for Gambit. This one does what their
;;; upstream/chez-init.scm does, and supplies the one thing Gambit does
;;; differently from the systems they tested.

;;; 0. Which tree: upstream/ (the authors' files as imported, one folder) when
;;; the environment variable EOPL_TREE is "upstream"; otherwise the copy this
;;; repository edits, src/ for the infrastructure and chapter files and tests/
;;; for the test harness, suite and driver. See chez/init.scm.

;; The folder of the test files, as a prefix relative to the chapter files'
;; folder, which becomes the current directory.
(define eopl-tree:tests-folder
  (if (equal? (getenv "EOPL_TREE" #f) "upstream")
      (begin (current-directory "upstream") "")
      (begin (current-directory "src") "../tests/")))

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
(load (string-append eopl-tree:tests-folder "test-harness.scm"))
(load (string-append eopl-tree:tests-folder "test-suite.scm"))
;; The tests this repository adds; the authors' tree has none.
(if (not (string=? eopl-tree:tests-folder ""))
    (load (string-append eopl-tree:tests-folder "added-tests.scm")))

;;; 3. Batch behaviour, as in chez/init.scm: record every wrong answer and go
;;; on, and make an eopl:error raised outside a test a Gambit error.

(set! stop-after-first? #f)

(set! eopl:error-stop
  (lambda ()
    (error "eopl:error-stop: the book's code reported an error outside a test")))

;;; 4. A way to survive an error of the Scheme system itself.
;;;
;;; The book's code reports its own errors through eopl:error, which the test
;;; harness catches. An error the Scheme system raises (an unbound variable,
;;; car of a non-pair) ends the run, and R5RS has no way to catch one. This
;;; calls a procedure of no arguments and returns its value, or the symbol
;;; error if the system raised an error. tests/check-define-datatype.scm uses
;;; it.

(define host:value-or-error
  (lambda (thunk)
    (with-exception-catcher
      (lambda (exception) 'error)
      thunk)))
