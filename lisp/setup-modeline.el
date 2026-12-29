;;; setup-modeline.el --- 按缓冲区用途组织状态栏 -*- lexical-binding: t; -*-

(require 'doom-modeline)

(setq doom-modeline-env-version nil
      doom-modeline-lsp-progress nil
      doom-modeline-buffer-encoding 'nondefault
      doom-modeline-enable-word-count t
      doom-modeline-continuous-word-count-modes '(org-mode)
      flymake-suppress-zero-counters t)

;; 在访问文件时识别项目，避免每次重绘都搜索目录。
(defvar-local my-modeline-project nil)
(defun my-modeline-update-project ()
  (setq my-modeline-project
        (when (and buffer-file-name (not (file-remote-p default-directory)))
          (let ((project (project-current))
                (module (and (derived-mode-p 'go-ts-mode 'go-mod-ts-mode)
                             (locate-dominating-file default-directory "go.mod"))))
            (cond (project (project-name project))
                  (module (file-name-nondirectory (directory-file-name module))))))))
(add-hook 'find-file-hook #'my-modeline-update-project)
(add-hook 'after-set-visited-file-name-hook #'my-modeline-update-project)

(doom-modeline-def-segment my-project
  (when (and my-modeline-project (> (window-width) 90))
    (propertize (concat " " my-modeline-project " ")
                'face (doom-modeline-face 'doom-modeline-project-name))))

;; 直接使用 Flymake 缓存的非零计数，并保留原生点击操作。
(doom-modeline-def-segment my-diagnostics
  (when (bound-and-true-p flymake-mode)
    (mapconcat
     (lambda (entry)
       (let ((count (string-trim (format-mode-line (cdr entry)))))
         (unless (equal count "")
           (concat " " (propertize (car entry) 'face (get-text-property 0 'face count))
                   count))))
     '(("E" . flymake-mode-line-error-counter)
       ("W" . flymake-mode-line-warning-counter)
       ("I" . flymake-mode-line-note-counter)) "")))

(defface my-modeline-progress
  '((t :inherit mode-line-emphasis))
  "Face for buffer scroll progress in the mode line."
  :group 'mode-line-faces)

(doom-modeline-def-segment my-position
  (let ((percent (/ (* 100 (- (point) (point-min)))
                    (max 1 (- (point-max) (point-min))))))
    (if (< (window-width) 80) "  %l:%c "
      (concat "  Ln %l, Col %c  "
              (propertize (format " %d%%%% " percent)
                          'face (doom-modeline-face 'my-modeline-progress))))))

(defvar my-eglot-servers)

(doom-modeline-def-segment my-server
  "Show the active Eglot server while keeping the LSP menu icon next to it."
  (let ((server (and (featurep 'eglot) (eglot-managed-p)
                     (eglot-current-server))))
    (cond
     ((and server (jsonrpc-running-p server))
      (propertize (concat " " (eglot--server-name server) " ")
                  'face (doom-modeline-face 'doom-modeline-lsp-success)))
     ((and buffer-file-name
           (boundp 'my-eglot-servers)
           (assq major-mode my-eglot-servers))
      (propertize " LSP offline " 'face (doom-modeline-face 'shadow))))))

(doom-modeline-def-modeline 'main
  '(bar my-project vcs buffer-info-simple remote-host matches selection-info)
  '(my-diagnostics lsp my-server input-method buffer-encoding major-mode my-position))
(doom-modeline-def-modeline 'my-org
  '(bar buffer-info-simple matches selection-info)
  '(word-count input-method buffer-encoding major-mode my-position))
(doom-modeline-def-modeline 'my-directory
  '(bar buffer-default-directory remote-host)
  '(major-mode my-position))
(doom-modeline-def-modeline 'my-tree '(bar " Files "))
(doom-modeline-def-modeline 'my-terminal
  '(bar buffer-info-simple)
  '(major-mode))
(add-to-list 'doom-modeline-mode-alist '(treemacs-mode . my-tree))
(add-to-list 'doom-modeline-mode-alist '(ghostel-mode . my-terminal))
(add-to-list 'doom-modeline-mode-alist '(org-mode . my-org) t)
(add-to-list 'doom-modeline-mode-alist '(dired-mode . my-directory))
;; Doom Modeline 在主模式切换后设置布局，此处最后隐藏启动页状态栏。
(defun my-modeline-hide-dashboard ()
  (when (derived-mode-p 'dashboard-mode)
    (setq-local mode-line-format nil)))
(add-hook 'after-change-major-mode-hook #'my-modeline-hide-dashboard 90)

(when (custom-theme-enabled-p 'tokyo-night)
  ;; 基础 face 优先于各段颜色，避免它提前继承 mode-line 的前景色。
  (set-face-attribute 'doom-modeline nil :inherit nil)
  (set-face-attribute 'doom-modeline-project-name nil
                      :foreground "#16161e" :background "#7aa2f7" :weight 'bold)
  (set-face-attribute 'doom-modeline-buffer-major-mode nil
                      :foreground "#bb9af7" :weight 'bold)
  (set-face-attribute 'my-modeline-progress nil
                      :foreground "#7dcfff" :background "#292e42" :weight 'bold)
  (set-face-attribute 'doom-modeline-bar nil :background "#7aa2f7")
  (dolist (face '(doom-modeline-vcs-default doom-modeline-lsp-success))
    (set-face-attribute face nil :foreground "#9ece6a")))

(provide 'setup-modeline)
