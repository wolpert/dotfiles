;;; slime.el --- SLIME for SBCL -*- lexical-binding: t; -*-
;;; Commentary:
;;; Common Lisp development with SLIME + SBCL.
;;; Quicklisp is loaded from ~/.sbclrc, so SLIME's SBCL has ql:quickload.
;;; Code:

;; Install the completion backend before SLIME loads, so slime-setup
;; below can find it.
(use-package slime-company
  :ensure t
  :defer t
  :config
  (setq slime-company-completion 'fuzzy))

(use-package slime
  :ensure t
  :init
  (setq inferior-lisp-program "sbcl"
        slime-lisp-implementations
        '((sbcl ("sbcl" "--dynamic-space-size" "2048")))
        ;; Local HyperSpec (apt hyperspec) for C-c C-d h.
        common-lisp-hyperspec-root "file:///usr/share/doc/hyperspec/")
  :config
  ;; slime-fancy:   REPL, inspector, autodoc, fuzzy completion, macrostep...
  ;; slime-asdf:    REPL shortcuts ,load-system ,test-system ,reload-system
  ;; slime-company: company-mode completion backend
  (slime-setup '(slime-fancy slime-asdf slime-company)))

;; Structural editing and paren colouring in Lisp buffers and the REPL.
(dolist (hook '(lisp-mode-hook slime-repl-mode-hook))
  (add-hook hook #'lispy-mode)
  (add-hook hook #'rainbow-delimiters-mode))

;;; slime.el ends here
