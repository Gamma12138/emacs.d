;;; setup-ui.el --- 主题、滚动、状态栏和启动页 -*- lexical-binding: t; -*-

;; 离线首次启动时保留内置深色主题作为后备。
(load-theme (if (memq 'tokyo-night (custom-available-themes))
                'tokyo-night
              'modus-vivendi) t)
(column-number-mode 1)
(global-hl-line-mode 1)
(dolist (hook '(prog-mode-hook yaml-ts-mode-hook toml-ts-mode-hook conf-mode-hook))
  (add-hook hook #'display-line-numbers-mode))

;; 键盘逐行平滑滚动，避免光标越界时整屏居中跳动；scroll-margin 保持 0 以配合像素滚动。
(setq scroll-conservatively 101
      scroll-margin 0
      scroll-preserve-screen-position t
      hscroll-step 1
      hscroll-margin 2
      mouse-wheel-progressive-speed nil)

(defvar pixel-scroll-precision-interpolate-page)
(declare-function pixel-scroll-interpolate-down "pixel-scroll" ())
(declare-function pixel-scroll-interpolate-up "pixel-scroll" ())

(defun my-scroll-page-down (&optional arg)
  "Scroll down smoothly by one page in GUI frames when ARG is nil."
  (interactive "^P")
  (if (and (null arg) (display-graphic-p)
           (bound-and-true-p pixel-scroll-precision-mode)
           pixel-scroll-precision-interpolate-page)
      (pixel-scroll-interpolate-down)
    (scroll-up-command arg)))

(defun my-scroll-page-up (&optional arg)
  "Scroll up smoothly by one page in GUI frames when ARG is nil."
  (interactive "^P")
  (if (and (null arg) (display-graphic-p)
           (bound-and-true-p pixel-scroll-precision-mode)
           pixel-scroll-precision-interpolate-page)
      (pixel-scroll-interpolate-up)
    (scroll-down-command arg)))

(put 'my-scroll-page-down 'scroll-command t)
(put 'my-scroll-page-up 'scroll-command t)

;; 图形界面按像素滚动，滚轮和翻页平滑过渡，不叠加额外惯性。
;; 用 remap 接管翻页命令，避免在 Ghostel 等终端缓冲区拦截 PageUp/PageDown。
(use-package pixel-scroll
  :defer t
  :custom
  (pixel-scroll-precision-interpolate-mice t)
  (pixel-scroll-precision-interpolate-page t)
  (pixel-scroll-precision-large-scroll-height 40.0)
  (pixel-scroll-precision-use-momentum nil)
  :config
  (keymap-unset pixel-scroll-precision-mode-map "<next>" t)
  (keymap-unset pixel-scroll-precision-mode-map "<prior>" t)
  (keymap-set pixel-scroll-precision-mode-map
              "<remap> <scroll-up-command>" #'my-scroll-page-down)
  (keymap-set pixel-scroll-precision-mode-map
              "<remap> <scroll-down-command>" #'my-scroll-page-up))

(defun my-icons-p (&optional frame)
  "Return non-nil if FRAME can render Nerd Font icons."
  (and (display-graphic-p frame)
       (with-selected-frame (or frame (selected-frame))
         (and (find-font (font-spec :family "Symbols Nerd Font Mono")) t))))

(defun my-disable-hl-line ()
  "Disable line highlighting in the current buffer."
  (setq-local global-hl-line-mode nil)
  (hl-line-mode -1))

(defvar doom-modeline-icon)
(defvar dashboard-buffer-name)
(defvar dashboard-set-heading-icons)
(defvar dashboard-set-file-icons)
(declare-function dashboard-open "dashboard" (&rest _))

(defun my-dashboard-initial-buffer ()
  "Refresh and return the Dashboard buffer for new `emacsclient' frames."
  (let ((icons (my-icons-p)))
    (when icons (require 'nerd-icons nil t))
    (setq dashboard-set-heading-icons icons
          dashboard-set-file-icons icons))
  (dashboard-open)
  (get-buffer dashboard-buffer-name))

(defun my-setup-gui-frame (&optional frame)
  "Enable GUI-only pixel scrolling and icons when a graphical FRAME opens."
  (when (display-graphic-p frame)
    (unless (bound-and-true-p pixel-scroll-precision-mode)
      (pixel-scroll-precision-mode 1))
    (when (my-icons-p frame)
      (require 'nerd-icons nil t)
      (setq doom-modeline-icon t
            dashboard-set-heading-icons t
            dashboard-set-file-icons t))))

;; 终端或缺少字体时使用文字，避免出现方框。
(use-package nerd-icons :defer t)
(use-package doom-modeline
  :init (setq doom-modeline-icon (my-icons-p))
  :config
  (require 'setup-modeline)
  (doom-modeline-mode 1))
(use-package dashboard
  :demand t
  :hook (dashboard-mode . my-disable-hl-line)
  :init
  (setq dashboard-startup-banner
        (let ((svg (expand-file-name
                    "images/icons/hicolor/scalable/apps/emacs.svg" data-directory)))
          (if (and (image-type-available-p 'svg) (file-readable-p svg)) svg 2))
        dashboard-image-extra-props '(:height 128)
        dashboard-items '((recents . 8) (projects . 5) (bookmarks . 5))
        dashboard-projects-backend 'project-el
        dashboard-set-heading-icons (my-icons-p)
        dashboard-set-file-icons (my-icons-p)
        dashboard-icon-type 'nerd-icons)
  :config
  ;; 单独使用 -nw 也应显示启动页，传入文件时保留文件窗口。
  (let ((command-line-args (delete "-nw" (copy-sequence command-line-args))))
    (dashboard-setup-startup-hook))
  (add-hook 'window-size-change-functions #'dashboard-resize-on-hook 100)
  ;; 启动完成后再设置 initial-buffer-choice，确保 daemon/emacsclient 新建无参窗口显示启动页，
  ;; 同时避免直接用 emacs <file> 启动时额外分屏。
  (add-hook 'emacs-startup-hook
            (lambda ()
              (setq initial-buffer-choice #'my-dashboard-initial-buffer))))

;; 同时支持直接启动和通过 emacsclient 新建的图形窗口。
(add-hook 'after-make-frame-functions #'my-setup-gui-frame)
(my-setup-gui-frame (selected-frame))

(provide 'setup-ui)
