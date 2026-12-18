;;; setup-lisp.el --- Lisp 编辑和交互环境 -*- lexical-binding: t; -*-

;; Paredit 接管括号配对，避免重复补全。
(defun my-enable-paredit ()
  (electric-pair-local-mode -1)
  (paredit-mode 1))

(use-package paredit
  :commands paredit-mode
  :hook ((emacs-lisp-mode lisp-mode ielm-mode sly-mrepl-mode) . my-enable-paredit))
(use-package rainbow-delimiters
  :hook ((emacs-lisp-mode lisp-mode ielm-mode sly-mrepl-mode) . rainbow-delimiters-mode))
(use-package ielm :bind ("C-c i" . ielm))

;; 仅在手动调用 M-x sly 时启动 SBCL。
(use-package sly
  :commands sly
  :hook (lisp-mode . sly-mode)
  :init (setq inferior-lisp-program "sbcl"))

(provide 'setup-lisp)
