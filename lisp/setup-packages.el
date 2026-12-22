;;; setup-packages.el --- 软件源与依赖安装 -*- lexical-binding: t; -*-

(require 'package)
(add-to-list 'package-archives '("melpa" . "https://melpa.org/packages/") t)
(package-initialize)
(require 'use-package)

;; popupinfo 随 Corfu 发布。内置包由 Emacs 自己管理。
(defconst my-packages
  '(tokyo-night doom-modeline nerd-icons dashboard treemacs treemacs-nerd-icons
    corfu cape vertico orderless
    marginalia consult embark embark-consult magit diff-hl tempel dape
    paredit rainbow-delimiters sly racket-mode zig-mode ghostel))

(defun my-install-packages ()
  "Refresh package archives and install any missing entries in `my-packages'."
  (interactive)
  (let ((missing (seq-remove #'package-installed-p my-packages)))
    (when missing
      (package-refresh-contents)
      (dolist (pkg missing)
        (condition-case err
            (package-install pkg)
          (error (display-warning 'setup-packages
                                  (format "%s: %s" pkg (error-message-string err)))))))))

(provide 'setup-packages)
