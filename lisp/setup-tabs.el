;;; setup-tabs.el --- 每个窗口独立的缓冲区标签 -*- lexical-binding: t; -*-

(require 'setup-ui)

(defun my-tab-name (buffer &optional _buffers)
  "显示 BUFFER 的名称，图形界面为文件添加类型图标。"
  (let ((file (buffer-local-value 'buffer-file-name buffer)))
    (concat " "
            ;; 用 display 保留图标字体，避免标签自身的 face 将其覆盖。
            (when (and file (display-graphic-p) my-icons-p (featurep 'nerd-icons))
              (concat (propertize " " 'display
                                  (nerd-icons-icon-for-file (file-name-nondirectory file)))
                      " "))
            (buffer-name buffer) " ")))

(use-package tab-line
  :demand t
  :bind (:map tab-line-mode-map
              ("C-c [" . tab-line-switch-to-prev-tab)
              ("C-c ]" . tab-line-switch-to-next-tab))
  :config
  (when my-icons-p (require 'nerd-icons nil t))
  ;; 同时过滤标签栏本身和窗口历史中的内部缓冲区。
  (setq tab-line-exclude-buffers '(or "^[ *]" (derived-mode dashboard-mode))
        tab-line-tabs-window-buffers-filter-function #'tab-line-tabs-non-excluded
        tab-line-tab-name-function #'my-tab-name
        tab-line-new-button-show nil
        tab-line-close-tab-function 'bury-buffer)
  ;; 复用原生关闭按钮的鼠标映射，修改过的文件用圆点标识。
  (setq tab-line-close-button
        (propertize "× " 'keymap tab-line-tab-close-map
                    'mouse-face 'tab-line-close-highlight 'help-echo "关闭标签")
        tab-line-close-modified-button
        (propertize "● " 'keymap tab-line-tab-close-map 'face 'warning
                    'mouse-face 'tab-line-close-highlight 'help-echo "尚未保存，关闭标签"))
  (when (custom-theme-enabled-p 'tokyo-night)
    (set-face-attribute 'tab-line-tab-current nil :foreground "#7aa2f7"
                        :background "#292e42" :weight 'bold)
    (set-face-attribute 'tab-line-tab-inactive nil :foreground "#a9b1d6"))
  (global-tab-line-mode 1))

(provide 'setup-tabs)
