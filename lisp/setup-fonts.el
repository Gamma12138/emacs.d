;;; setup-fonts.el --- 图形界面字体 -*- lexical-binding: t; -*-

(defun my-setup-fonts (frame)
  "在图形 FRAME 中使用 Maple Mono NF CN，缺少字体时保留系统默认值。"
  (when (display-graphic-p frame)
    (with-selected-frame frame
      (let ((family "Maple Mono NF CN"))
        (when (find-font (font-spec :family family))
          (set-face-attribute 'default frame :family family)
          (set-face-attribute 'fixed-pitch frame :family family)
          ;; 避免中文字符回退到其他比例的字体。
          (set-fontset-font t 'han (font-spec :family family) frame))))))

;; 同时支持直接启动和通过 emacsclient 新建的窗口。
(add-hook 'after-make-frame-functions #'my-setup-fonts)
(my-setup-fonts (selected-frame))

(provide 'setup-fonts)
