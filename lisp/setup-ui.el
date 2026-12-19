;;; setup-ui.el --- 主题、状态栏和启动页 -*- lexical-binding: t; -*-

;; 离线首次启动时保留内置深色主题作为后备。
(load-theme (if (memq 'tokyo-night (custom-available-themes))
                'tokyo-night
              'modus-vivendi) t)
(column-number-mode 1)
(global-hl-line-mode 1)
(add-hook 'prog-mode-hook #'display-line-numbers-mode)

;; 图形界面按像素滚动，滚轮和翻页键平滑过渡，不叠加额外惯性。
(use-package pixel-scroll
  :if (display-graphic-p)
  :custom
  (pixel-scroll-precision-interpolate-mice t)
  (pixel-scroll-precision-interpolate-page t)
  :config (pixel-scroll-precision-mode 1))

;; 终端或缺少字体时使用文字，避免出现方框。
(use-package nerd-icons :defer t)
(defconst my-icons-p
  (and (display-graphic-p) (find-font (font-spec :family "Symbols Nerd Font Mono")) t))
(use-package doom-modeline
  :init (setq doom-modeline-icon my-icons-p)
  :config
  (require 'setup-modeline)
  (doom-modeline-mode 1))
(use-package dashboard
  :init
  (setq dashboard-startup-banner
        (let ((icon (expand-file-name
                     "images/icons/hicolor/128x128/apps/emacs.png" data-directory)))
          (if (and (display-images-p) (file-readable-p icon)) icon 'official))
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
