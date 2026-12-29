;;; setup-dev.el --- 语法分析、语言服务和版本控制 -*- lexical-binding: t; -*-

(defconst my-treesit-modes
  '(;; 系统与脚本
    rust-ts-mode
    go-ts-mode
    go-mod-ts-mode
    go-work-ts-mode
    c-ts-mode
    python-ts-mode
    bash-ts-mode
    ;; Web 与 TypeScript
    mhtml-ts-mode
    css-ts-mode
    js-ts-mode
    typescript-ts-mode
    tsx-ts-mode
    ;; 常用配置文件
    json-ts-mode
    yaml-ts-mode
    toml-ts-mode
    dockerfile-ts-mode)
  "Built-in Tree-sitter major modes enabled by default.")

(defconst my-treesit-grammars
  '(rust go gomod gowork c python bash
    html css javascript jsdoc typescript tsx
    json yaml toml dockerfile)
  "Tree-sitter grammar libraries installed by `my-install-grammars'.")

(use-package treesit
  :config
  ;; 让 Emacs 31 按语法库可用性选择模式。
  (setopt treesit-enabled-modes my-treesit-modes))

;; 补全内置 auto-mode-alist 尚未涵盖的现代前端与配置文件后缀。
(dolist (entry '(("\\.[cm]js\\'" . javascript-mode)
                 ("\\.[cm]ts\\'" . typescript-ts-mode-maybe)
                 ("\\.jsonc\\'" . js-json-mode)
                 ("\\.env\\(?:\\..*\\)?\\'" . conf-mode)))
  (add-to-list 'auto-mode-alist entry))

(defun my-install-grammars ()
  "Install missing Tree-sitter grammars listed in `my-treesit-grammars'."
  (interactive)
  ;; 加载对应内置模式，复用 Emacs 31 固定版本的语法库源。
  (dolist (lib '(rust-ts-mode go-ts-mode c-ts-mode python sh-script
                 html-ts-mode mhtml-ts-mode css-mode js typescript-ts-mode
                 json-ts-mode yaml-ts-mode toml-ts-mode dockerfile-ts-mode))
    (require lib))
  (dolist (lang my-treesit-grammars)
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

(defconst my-eglot-servers
  '((rust-ts-mode . ("rust-analyzer"))
    (go-ts-mode . ("gopls"))
    (c-ts-mode . ("clangd"))
    (zig-mode . ("zls"))
    (python-ts-mode . ("ty" "basedpyright-langserver" "pyright-langserver" "pylsp" "ruff"))
    (bash-ts-mode . ("bash-language-server"))
    (mhtml-ts-mode . ("vscode-html-language-server"))
    (html-ts-mode . ("vscode-html-language-server"))
    (css-ts-mode . ("vscode-css-language-server"))
    (js-ts-mode . ("typescript-language-server"))
    (typescript-ts-mode . ("typescript-language-server"))
    (tsx-ts-mode . ("typescript-language-server"))
    (json-ts-mode . ("vscode-json-language-server"))
    (yaml-ts-mode . ("yaml-language-server"))
    (toml-ts-mode . ("tombi"))
    (dockerfile-ts-mode . ("docker-langserver"))
    (clojure-ts-mode . ("clojure-lsp"))
    (clojure-ts-clojurescript-mode . ("clojure-lsp"))
    (clojure-ts-clojurec-mode . ("clojure-lsp")))
  "Map Eglot-managed major modes to candidate LSP server executables.")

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
    (let* ((servers (alist-get major-mode my-eglot-servers))
           (bin (seq-some #'executable-find servers)))
      (when (and bin
                 ;; rustup 可能只有代理程序，尚未安装组件。
                 (or (not (eq major-mode 'rust-ts-mode))
                     (my-rust-analyzer-ready-p bin)))
        (eglot-ensure)))))

(defvar eglot-server-programs)

;; Eglot 接入各语言服务，并自动对接 Flymake、Eldoc、Xref 与补全。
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
  (dolist (entry my-eglot-servers)
    (add-hook (intern (format "%s-hook" (car entry))) #'my-eglot-maybe-start))
  :config
  ;; mhtml-ts-mode 同时继承 js-mode，显式指定 HTML 服务器避免误启 typescript-language-server。
  (add-to-list 'eglot-server-programs
               '((mhtml-ts-mode html-ts-mode) "vscode-html-language-server" "--stdio"))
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
