;;; chez/init.scm -- load the book's infrastructure into a current Chez Scheme.
;;;
;;; Start Chez Scheme in the repository's root and load this file; it leaves the
;;; current directory at upstream/, where the book's files load each other by
;;; relative name:
;;;
;;;     scheme chez/init.scm          ; then, at the prompt: (load "3-5.scm") (run-all)
;;;
;;; It does three things the authors' own upstream/chez-init.scm (written for
;;; Chez Scheme 6.1) does not, and then loads that file unchanged.

(current-directory "upstream")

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

;; Every file of the book except the init files of the other Scheme systems.
(define chez-init:book-files
  (filter
    (lambda (file)
      (and (chez-init:ends-with? file ".scm")
           (not (chez-init:ends-with? file "-init.scm"))))
    (directory-list ".")))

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

;;; 2. The authors' init file, unchanged: it loads r5rs.scm, sllgen.scm,
;;; define-datatype.scm, test-harness.scm and test-suite.scm, and points the
;;; pretty-printers at Chez's.

(load "chez-init.scm")

;;; 3. Batch behaviour.
;;;
;;; The authors' file sets eopl:error-stop to break, which waits at Chez's
;;; break prompt, and the test harness calls it after the first wrong answer
;;; (stop-after-first?). Here a wrong answer is recorded and the run goes on,
;;; so one run reports every failure; and an eopl:error raised outside a test
;;; is a Chez error, which ends a script with a failing status.

(set! stop-after-first? #f)

(set! eopl:error-stop
  (lambda ()
    (error 'eopl:error-stop "the book's code reported an error outside a test")))
