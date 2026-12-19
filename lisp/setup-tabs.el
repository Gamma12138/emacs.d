;;; setup-tabs.el --- 每个窗口独立的缓冲区标签 -*- lexical-binding: t; -*-

(require 'setup-ui)

(defun my-tab-format (tab tabs)
  "Insert file icons into native TAB labels while keeping default mouse actions."
  (let* ((label (tab-line-tab-name-format-default tab tabs))
         (file (and (bufferp tab) (buffer-local-value 'buffer-file-name tab)))
         (icon (when (and file (my-icons-p) (featurep 'nerd-icons))
                 (nerd-icons-icon-for-file (file-name-nondirectory file))))
         (prefix (if icon (concat " " icon " ") (copy-sequence " "))))
    ;; 直接在标签文字上叠加图标字体，避免 display 替换串露出底色。
    (set-text-properties 0 (length prefix) (text-properties-at 0 label) prefix)
    (when icon
      (add-face-text-property 1 (1- (length prefix))
                              (get-text-property 0 'face icon) nil prefix))
    (concat prefix label)))

(defun my-tab-name (buffer &optional _buffers)
  "Add spacing between BUFFER name and the close button."
  (concat (buffer-name buffer) " "))

(use-package tab-line
  :demand t
  :bind (:map tab-line-mode-map
              ("C-c [" . tab-line-switch-to-prev-tab)
              ("C-c ]" . tab-line-switch-to-next-tab))
  :config
  (when (my-icons-p) (require 'nerd-icons nil t))
  ;; 同时过滤标签栏本身和窗口历史中的内部缓冲区。
  (setq tab-line-exclude-buffers '(or "^[ *]" (derived-mode dashboard-mode))
        tab-line-tabs-window-buffers-filter-function #'tab-line-tabs-non-excluded
        tab-line-tab-name-function #'my-tab-name
        tab-line-tab-name-format-function #'my-tab-format
        tab-line-new-button-show nil
        tab-line-close-tab-function 'bury-buffer)
  ;; 复用原生关闭按钮的鼠标映射，修改过的文件用圆点标识。
  (setq tab-line-close-button
        (propertize "× " 'keymap tab-line-tab-close-map
                    'mouse-face 'tab-line-close-highlight 'help-echo "Close tab")
        tab-line-close-modified-button
        (propertize "● " 'keymap tab-line-tab-close-map 'face 'warning
                    'mouse-face 'tab-line-close-highlight
                    'help-echo "Unsaved changes; close tab"))
  (when (custom-theme-enabled-p 'tokyo-night)
    (set-face-attribute 'tab-line-tab-current nil :foreground "#7aa2f7"
                        :background "#292e42" :weight 'bold)
    (set-face-attribute 'tab-line-tab-inactive nil :foreground "#a9b1d6"))
  (global-tab-line-mode 1))

(provide 'setup-tabs)
