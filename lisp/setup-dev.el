;;; setup-dev.el --- 语法分析、语言服务和版本控制 -*- lexical-binding: t; -*-

(use-package treesit
  :config
  ;; 让 Emacs 31 按语法库可用性选择模式。
  (setopt treesit-enabled-modes
          '(rust-ts-mode go-ts-mode go-mod-ts-mode go-work-ts-mode c-ts-mode)))

(defun my-install-grammars ()
  "Install missing Tree-sitter grammars for Rust, Go, and C."
  (interactive)
  ;; 加载对应模式，复用 Emacs 31 内置并固定版本的语法库源。
  (dolist (mode '(rust-ts-mode go-ts-mode c-ts-mode))
    (require mode))
  (dolist (lang '(rust go gomod gowork c))
    (unless (treesit-language-available-p lang)
      (treesit-install-language-grammar lang))))

;; 保留 gofmt 的制表符，让显示宽度和自动缩进都按 4 列计算。
(defun my-go-indent ()
  (setq-local tab-width 4
              go-ts-indent-offset 4))

(use-package go-ts-mode
  :hook ((go-ts-mode go-mod-ts-mode go-work-ts-mode) . my-go-indent))

(use-package zig-mode :mode "\\.zig\\'")
(use-package xref :defer t)
(use-package flymake
  :bind (("M-g n" . flymake-goto-next-error)
         ("M-g p" . flymake-goto-prev-error)
         ("C-c !" . flymake-show-buffer-diagnostics)))

(defvar my-rust-analyzer-ready nil
  "Cached (PATH . READY-P) probe result for rust-analyzer.")

(defun my-rust-analyzer-ready-p (bin)
  "Return non-nil if BIN is a working rust-analyzer binary, caching the result."
  (unless (equal (car my-rust-analyzer-ready) bin)
    (setq my-rust-analyzer-ready
          (cons bin (equal 0 (call-process bin nil nil nil "--version")))))
  (cdr my-rust-analyzer-ready))

(defun my-eglot-maybe-start ()
  "Start Eglot automatically for local files when a matching server is installed."
  (when (and buffer-file-name (not (file-remote-p buffer-file-name)))
    (let* ((server (pcase major-mode
                     ('rust-ts-mode "rust-analyzer")
                     ('go-ts-mode "gopls")
                     ('c-ts-mode "clangd")
                     ('zig-mode "zls")))
           (bin (and server (executable-find server))))
      (when (and bin
                 ;; rustup 可能只有代理程序，尚未安装组件。
                 (or (not (eq major-mode 'rust-ts-mode))
                     (my-rust-analyzer-ready-p bin)))
        (eglot-ensure)))))

;; Eglot 自带这四种语言的服务映射，并接入 Flymake、Eldoc、Xref。
(use-package eglot
  :commands eglot-ensure
  ;; Emacs 31 的 Eglot 按服务器能力自动启用语义高亮和内联提示。
  :init
  (setq eglot-autoshutdown t
        eglot-sync-connect nil)
  (setq-default eglot-workspace-configuration
                '(:gopls (:semanticTokens t
                         :hints (:assignVariableTypes t
                                  :rangeVariableTypes t
                                  :parameterNames t))))
  :hook ((rust-ts-mode go-ts-mode c-ts-mode zig-mode) . my-eglot-maybe-start)
  :bind (:map eglot-mode-map
              ("C-c l r" . eglot-rename)
              ("C-c l a" . eglot-code-actions)
              ("C-c l f" . eglot-format-buffer)
              ("C-c l h" . eglot-inlay-hints-mode)
              ("C-c l s" . eglot-semantic-tokens-mode)))
(use-package dape :bind ("C-c d" . dape))
(use-package magit :bind ("C-x g" . magit-status))
(defun my-diff-hl-sync-frame (&optional frame)
  "Enable `diff-hl-margin-mode' only when no graphical FRAME is active."
  (when (fboundp 'diff-hl-margin-mode)
    (diff-hl-margin-mode
     (if (or (display-graphic-p frame)
             (seq-some #'display-graphic-p (frame-list)))
         -1
       1))))

(use-package diff-hl
  :hook (magit-post-refresh . diff-hl-magit-post-refresh)
  :demand t
  :config
  (global-diff-hl-mode 1)
  (add-hook 'after-make-frame-functions #'my-diff-hl-sync-frame)
  (my-diff-hl-sync-frame (selected-frame)))

(provide 'setup-dev)
