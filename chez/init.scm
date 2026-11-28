;;; chez/init.scm -- load the book's infrastructure into a current Chez Scheme.
;;;
;;; Start Chez Scheme in the repository's root and load this file; it leaves the
;;; current directory at the folder of the chapter files, which load each other
;;; by relative name:
;;;
;;;     scheme chez/init.scm          ; then, at the prompt: (load "3-5.scm") (run-all)
;;;
;;; It does what the authors' own upstream/chez-init.scm (written for Chez
;;; Scheme 6.1) does, and two things that file does not (sections 1 and 3).

;;; 0. Which tree.
;;;
;;; The repository holds the book's code twice: upstream/, the authors' files
;;; as imported and never edited, all in one folder; and the copy this
;;; repository edits, with the infrastructure and chapter files in src/ and the
;;; test harness, suite and driver in tests/. The environment variable
;;; EOPL_TREE chooses: "upstream", or anything else (or unset) for the copy.

;; The folder of the test files, as a prefix relative to the chapter files'
;; folder, which becomes the current directory.
(define eopl-tree:tests-folder
  (if (equal? (getenv "EOPL_TREE") "upstream")
      (begin (current-directory "upstream") "")
      (begin (current-directory "src") "../tests/")))

;;; 1. Names the book defines that Chez Scheme now binds itself.
;;;
;;; The book's files define environment?, environment, iota, remv, subst,
;;; remove and exp. Chez Scheme 10 has primitives with those names. A form that
;;; mentions such a name before the book's own definition has been loaded is
;;; compiled against the primitive and never sees the definition: 3-5.scm
;;; declares a closure's env field with the predicate environment? fourteen
;;; lines before it defines the environment datatype, so every closure was
;;; checked with Chez's environment? and rejected.
;;;
;;; Giving each such name a top-level binding of its own first, holding the
;;; primitive's value, makes it an ordinary variable that the book's later
;;; definition assigns, as in a Scheme with one top-level namespace.

;; The names a top-level form defines: (define name ...), (define (name ...) ...)
;; and (define-datatype type type? (variant ...) ...).
(define chez-init:defined-names
  (lambda (form)
    (cond
      ((and (pair? form) (eq? (car form) 'define) (pair? (cdr form)))
       (let ((target (cadr form)))
         (list (if (pair? target) (car target) target))))
      ((and (pair? form) (eq? (car form) 'define-datatype)
            (pair? (cdr form)) (pair? (cddr form)))
       (append (list (cadr form) (caddr form)) (map car (cdddr form))))
      (else '()))))

(define chez-init:file-names
  (lambda (file)
    (call-with-input-file file
      (lambda (port)
        (let loop ((names '()))
          (let ((form (read port)))
            (if (eof-object? form)
                names
                (loop (append (chez-init:defined-names form) names)))))))))

(define chez-init:ends-with?
  (lambda (string suffix)
    (let ((n (string-length string)) (m (string-length suffix)))
      (and (>= n m) (string=? (substring string (- n m) n) suffix)))))

;; Every file of the book in the chosen tree, except the authors' init files.
(define chez-init:book-files
  (filter
    (lambda (file)
      (and (chez-init:ends-with? file ".scm")
           (not (chez-init:ends-with? file "-init.scm"))))
    (append
      (directory-list ".")
      (if (string=? eopl-tree:tests-folder "")
          '()
          (map (lambda (file) (string-append eopl-tree:tests-folder file))
               (directory-list eopl-tree:tests-folder))))))

(define chez-init:shadowed-primitives '())

(for-each
  (lambda (file)
    (for-each
      (lambda (name)
        (if (and (symbol? name)
                 (top-level-bound? name (scheme-environment))
                 (not (memq name chez-init:shadowed-primitives)))
            (begin
              (define-top-level-value name
                (top-level-value name (scheme-environment)))
              (set! chez-init:shadowed-primitives
                (cons name chez-init:shadowed-primitives)))))
      (chez-init:file-names file)))
  chez-init:book-files)

;;; 2. What the authors' init file for Chez Scheme does: load the
;;; infrastructure and point the pretty-printers at Chez's. r5rs.scm copies its
;;; plain printer into each of the three names, so all three are set.

(load "r5rs.scm")

(set! sllgen:pretty-print pretty-print)
(set! eopl:pretty-print pretty-print)
(set! define-datatype:pretty-print pretty-print)

(load "sllgen.scm")
(load "define-datatype.scm")
(load (string-append eopl-tree:tests-folder "test-harness.scm"))
(load (string-append eopl-tree:tests-folder "test-suite.scm"))
;; The tests this repository adds; the authors' tree has none.
(if (not (string=? eopl-tree:tests-folder ""))
    (load (string-append eopl-tree:tests-folder "added-tests.scm")))

;;; 3. Batch behaviour.
;;;
;;; The authors' init file sets eopl:error-stop to break, which waits at Chez's
;;; break prompt, and the test harness calls it after the first wrong answer
;;; (stop-after-first?). Here a wrong answer is recorded and the run goes on,
;;; so one run reports every failure; and an eopl:error raised outside a test
;;; is a Chez error, which ends a script with a failing status.

(set! stop-after-first? #f)

(set! eopl:error-stop
  (lambda ()
    (error 'eopl:error-stop "the book's code reported an error outside a test")))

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
    (call/cc
      (lambda (escape)
        (with-exception-handler
          (lambda (condition) (escape 'error))
          thunk)))))
