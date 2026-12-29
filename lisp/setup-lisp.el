;;; setup-lisp.el --- Lisp 编辑和交互环境 -*- lexical-binding: t; -*-

(require 'setup-core)

(defvar paredit-mode-map)
(defvar racket-program)
(declare-function racket-xp-mode "racket-xp" (&optional arg))

;; Paredit 接管括号配对，避免重复补全。
(defun my-enable-paredit ()
  (electric-pair-local-mode -1)
  (paredit-mode 1))

(use-package paredit
  :commands paredit-mode
  :hook ((emacs-lisp-mode lisp-mode ielm-mode sly-mrepl-mode
          racket-mode racket-repl-mode clojure-ts-mode cider-repl-mode)
         . my-enable-paredit)
  :config
  ;; 保留 REPL 的回车提交，换行缩进仍可用 C-j。
  (keymap-unset paredit-mode-map "RET" t))
(use-package rainbow-delimiters
  :hook ((emacs-lisp-mode lisp-mode ielm-mode sly-mrepl-mode
          racket-mode racket-repl-mode clojure-ts-mode cider-repl-mode)
         . rainbow-delimiters-mode))
(use-package ielm :bind ("C-c i" . ielm))

;; 仅在手动调用 M-x sly 时启动 SBCL。
(use-package sly
  :commands sly
  :hook (lisp-mode . sly-mode)
  :init (setq inferior-lisp-program "sbcl"))

(defun my-racket-xp-maybe-enable ()
  "Enable `racket-xp-mode' for local buffers when `racket' is installed."
  (when (and (not (file-remote-p default-directory))
             (executable-find racket-program))
    (racket-xp-mode 1)))

(use-package racket-mode
  :mode ("\\.rkt[dl]?\\'" . racket-mode)
  :hook (racket-mode . my-racket-xp-maybe-enable)
  :init
  (let ((racket-dir (expand-file-name "racket-mode/" my-state-dir)))
    (setq racket-doc-index-directory racket-dir
          racket-repl-history-directory racket-dir
          racket-repl-command-file (expand-file-name "repl.rkt" racket-dir))))

(use-package clojure-ts-mode
  :mode (("\\.\\(?:clj\\|edn\\|bb\\)\\'" . clojure-ts-mode)
         ("\\.cljs\\'" . clojure-ts-clojurescript-mode)
         ("\\.cljc\\'" . clojure-ts-clojurec-mode)))

;; 按需使用 M-x cider-jack-in-clj / cider-jack-in-cljs / cider-jack-in-clj&cljs 启动 REPL。
(use-package cider
  :commands (cider-jack-in-clj cider-jack-in-cljs cider-jack-in-clj&cljs cider-connect)
  :init
  (setq cider-repl-history-file (expand-file-name "cider-repl-history" my-state-dir)
        cider-save-file-on-load t
        cider-repl-display-help-banner nil))

(provide 'setup-lisp)
