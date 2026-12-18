;;; setup-core.el --- 文件、项目与终端 -*- lexical-binding: t; -*-

;; 集中保存运行状态，避免在源码旁留下备份。
(defconst my-state-dir (locate-user-emacs-file "var/"))
(make-directory my-state-dir t)
(setq backup-directory-alist `(("." . ,my-state-dir))
      auto-save-file-name-transforms `((".*" ,my-state-dir t))
      recentf-save-file (expand-file-name "recentf" my-state-dir)
      savehist-file (expand-file-name "history" my-state-dir)
      project-list-file (expand-file-name "projects" my-state-dir)
      bookmark-default-file (expand-file-name "bookmarks" my-state-dir)
      eshell-directory-name (expand-file-name "eshell/" my-state-dir))
(setq-default indent-tabs-mode nil)
(delete-selection-mode 1)
(electric-pair-mode 1)

(use-package recentf
  :custom (recentf-max-saved-items 150)
  :config (recentf-mode 1))
(use-package savehist :config (savehist-mode 1))
;; 保留 C-x p 项目前缀和 C-x d 目录入口。
(use-package project :defer t)
(use-package dired
  :custom (dired-dwim-target t)
  (dired-kill-when-opening-new-dired-buffer t))
(defun my-speedbar-icons-p ()
  ;; Emacs 31 的窗口版 Speedbar 初始化时可能仍是 fundamental-mode。
  (and (eq (current-buffer) speedbar-buffer)
       (display-graphic-p) (bound-and-true-p my-icons-p)
       (featurep 'nerd-icons)))

(defun my-speedbar-icon (&rest _)
  "只替换行首按钮的外观，保留 Speedbar 的层级数据和点击动作。"
  (when (my-speedbar-icons-p)
    (save-match-data
      (save-excursion
        (beginning-of-line)
        (when (looking-at "[0-9]+: *\\([<[]\\([-+?]\\)[]>]\\) \\(.+\\)$")
          (let* ((start (match-beginning 1))
                 (end (match-end 1))
                 (state (char-after (match-beginning 2)))
                 (name (match-string-no-properties 3))
                 (arrow (pcase state
                          (?- (nerd-icons-codicon "nf-cod-chevron_down"))
                          (?+ (nerd-icons-codicon "nf-cod-chevron_right"))
                          (_ " ")))
                 (icon (cond
                        ((eq (char-after start) ?<)
                         (nerd-icons-faicon (if (eq state ?-) "nf-fa-folder_open"
                                              "nf-fa-folder") :face 'nerd-icons-blue))
                        ((member name '("go.mod" "go.sum" "go.work"))
                         (nerd-icons-icon-for-file "main.go"))
                        (t (nerd-icons-icon-for-file name)))))
            (with-silent-modifications
              (put-text-property start end 'display (concat arrow " " icon)))))))))

(defun my-speedbar-insert-icon (&rest _)
  "在文件行插入后立即装饰，避免刷新或展开时丢失图标。"
  (save-excursion
    (forward-line -1)
    (my-speedbar-icon)))

(defun my-speedbar-root (directory _index)
  "保留完整路径供 Speedbar 导航，仅显示最后一级目录。"
  (when (my-speedbar-icons-p)
    (save-excursion
      (forward-line -1)
      (let ((name (file-name-nondirectory (directory-file-name directory))))
        (with-silent-modifications
          (put-text-property
           (point) (line-end-position) 'display
           (concat (nerd-icons-faicon "nf-fa-folder_open" :face 'nerd-icons-blue)
                   " " (propertize (if (equal name "") "/" name)
                                   'face 'speedbar-directory-face))))))))

(defun my-speedbar-open-in-editor (original file)
  "侧栏普通打开时复用最近的编辑窗口，保留特殊点击的原生行为。"
  (let ((editor (and (not dframe-power-click)
                     (eq (speedbar-frame-or-window) 'window)
                     (get-mru-window (selected-frame) nil nil t))))
    (if editor
        (progn
          (select-window editor)
          (switch-to-buffer (find-file-noselect file)))
      (funcall original file))))

(use-package speedbar
  :bind ("C-c s" . speedbar)
  :init
  ;; Emacs 31 支持同一框架内的专用侧栏，颜色沿用 Tokyo Night。
  (setq speedbar-prefer-window t
        speedbar-window-side 'left
        speedbar-window-default-width 30
        speedbar-show-unknown-files t
        speedbar-indentation-width 2
        speedbar-directory-button-trim-method nil
        speedbar-use-images nil)
  :config
  (when (custom-theme-enabled-p 'tokyo-night)
    (set-face-attribute 'speedbar-selected-face nil :background "#292e42" :weight 'bold))
  (advice-add 'speedbar-directory-buttons :after #'my-speedbar-root)
  (advice-add 'speedbar-make-tag-line :after #'my-speedbar-insert-icon)
  (advice-add 'speedbar-change-expand-button-char :after #'my-speedbar-icon)
  (advice-add 'speedbar-find-file-in-frame :around #'my-speedbar-open-in-editor))
(use-package eshell :bind ("C-c e" . eshell))
(use-package which-key :config (which-key-mode 1))

(provide 'setup-core)
