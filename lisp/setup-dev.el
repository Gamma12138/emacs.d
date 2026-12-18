;;; setup-dev.el --- 语法分析、语言服务和版本控制 -*- lexical-binding: t; -*-

(use-package treesit
  :config
  ;; 让 Emacs 31 按语法库可用性选择模式。
  (setopt treesit-enabled-modes '(rust-ts-mode go-ts-mode c-ts-mode))
  (dolist (lang '(rust go c))
    (setf (alist-get lang treesit-language-source-alist)
          (list (format "https://github.com/tree-sitter/tree-sitter-%s" lang)))))

(defun my-install-grammars ()
  "按需安装 Rust、Go 和 C 语法库。"
  (interactive)
  (dolist (lang '(rust go c))
    (unless (treesit-language-available-p lang)
      (treesit-install-language-grammar lang))))

(use-package zig-mode :mode "\\.zig\\'")
(use-package eldoc :config (global-eldoc-mode 1))
(use-package xref :defer t)
(use-package flymake
  :bind (("M-g n" . flymake-goto-next-error)
         ("M-g p" . flymake-goto-prev-error)
         ("C-c !" . flymake-show-buffer-diagnostics)))

(defun my-eglot-maybe-start ()
  "仅为本地文件启动可用的语言服务器。"
  (when (and buffer-file-name (not (file-remote-p buffer-file-name)))
    (let ((server (pcase major-mode
                    ('rust-ts-mode "rust-analyzer")
                    ('go-ts-mode "gopls")
                    ('c-ts-mode "clangd")
                    ('zig-mode "zls"))))
      (when (and server (executable-find server)
                 ;; rustup 可能只有代理程序，尚未安装组件。
                 (or (not (eq major-mode 'rust-ts-mode))
                     (equal 0 (call-process server nil nil nil "--version"))))
        (eglot-ensure)))))

;; Eglot 自带这四种语言的服务映射，并接入 Flymake、Eldoc、Xref。
(use-package eglot
  :commands eglot-ensure
  ;; Emacs 31 的 Eglot 自动启用内联提示，gopls 需要另行指定提示种类。
  :init
  (setq-default eglot-workspace-configuration
                '(:gopls (:hints (:assignVariableTypes t
                                  :rangeVariableTypes t
                                  :parameterNames t))))
  :hook ((rust-ts-mode go-ts-mode c-ts-mode zig-mode) . my-eglot-maybe-start)
  :bind (("C-c l r" . eglot-rename)
         ("C-c l a" . eglot-code-actions)
         ("C-c l f" . eglot-format-buffer)
         :map eglot-mode-map
         ("C-c l h" . eglot-inlay-hints-mode)))
(use-package dape :bind ("C-c d" . dape))
(use-package magit :bind ("C-x g" . magit-status))
(use-package diff-hl
  :hook (magit-post-refresh . diff-hl-magit-post-refresh)
  :demand t
  :config
  (global-diff-hl-mode 1)
  (unless (display-graphic-p) (diff-hl-margin-mode 1)))

(provide 'setup-dev)
