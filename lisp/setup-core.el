;;; setup-core.el --- 文件、项目与终端 -*- lexical-binding: t; -*-

;; 集中保存运行状态，避免在源码旁留下备份。
(defconst my-state-dir (locate-user-emacs-file "var/"))
(make-directory my-state-dir t)
(setq backup-directory-alist `(("." . ,my-state-dir))
      auto-save-file-name-transforms `((".*" ,my-state-dir t))
      auto-save-list-file-prefix (expand-file-name "auto-save-list/.saves-" my-state-dir)
      lock-file-name-transforms `((".*" ,my-state-dir t))
      recentf-save-file (expand-file-name "recentf" my-state-dir)
      save-place-file (expand-file-name "places" my-state-dir)
      savehist-file (expand-file-name "history" my-state-dir)
      project-list-file (expand-file-name "projects" my-state-dir)
      bookmark-default-file (expand-file-name "bookmarks" my-state-dir)
      eshell-directory-name (expand-file-name "eshell/" my-state-dir)
      tramp-persistency-file-name (expand-file-name "tramp" my-state-dir)
      use-short-answers t
      global-auto-revert-non-file-buffers t)
(setq-default indent-tabs-mode nil)
(delete-selection-mode 1)
(electric-pair-mode 1)
(global-auto-revert-mode 1)
(save-place-mode 1)
(winner-mode 1)
(global-so-long-mode 1)

(use-package recentf
  :custom
  (recentf-max-saved-items 150)
  (recentf-exclude
   (list (rx (or "/.cache/" "/var/" "/elpa/" "/eln-cache/"))))
  :config (recentf-mode 1))
(use-package savehist :config (savehist-mode 1))
;; 保留 C-x p 项目前缀和 C-x d 目录入口。
(use-package project :defer t)
(use-package dired
  :custom (dired-dwim-target t)
  (dired-kill-when-opening-new-dired-buffer t))
(use-package which-key :config (which-key-mode 1))

(provide 'setup-core)
