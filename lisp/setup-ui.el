;;; setup-ui.el --- 主题、状态栏和启动页 -*- lexical-binding: t; -*-

(load-theme 'modus-vivendi t)
(column-number-mode 1)
(global-hl-line-mode 1)
(add-hook 'prog-mode-hook #'display-line-numbers-mode)

;; 终端或缺少字体时使用文字，避免出现方框。
(use-package nerd-icons :defer t)
(defconst my-icons-p
  (and (display-graphic-p) (find-font (font-spec :family "Symbols Nerd Font Mono")) t))
(use-package doom-modeline
  :init (setq doom-modeline-icon my-icons-p)
  :config (doom-modeline-mode 1))
(use-package dashboard
  :init
  (setq dashboard-startup-banner 'official
        dashboard-items '((recents . 8) (projects . 5) (bookmarks . 5))
        dashboard-projects-backend 'project-el
        dashboard-set-heading-icons my-icons-p
        dashboard-set-file-icons my-icons-p
        dashboard-icon-type 'nerd-icons)
  :config
  ;; 单独使用 -nw 也应显示启动页，传入文件时保留文件窗口。
  (let ((command-line-args (delete "-nw" (copy-sequence command-line-args))))
    (dashboard-setup-startup-hook)))

(provide 'setup-ui)
