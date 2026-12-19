;;; setup-completion.el --- 小缓冲区与正文补全 -*- lexical-binding: t; -*-

(setq read-file-name-completion-ignore-case t
      read-buffer-completion-ignore-case t
      tab-always-indent 'complete)

(use-package vertico
  :custom (vertico-cycle t)
  :config (vertico-mode 1))
(use-package orderless
  :custom
  (completion-styles '(orderless basic))
  ;; 文件路径保留分段匹配，兼容远程目录。
  (completion-category-overrides '((file (styles partial-completion basic)))))
(use-package marginalia :config (marginalia-mode 1))
(use-package consult
  :bind (("C-s" . consult-line)
         ("C-x b" . consult-buffer)
         ("C-c r" . consult-ripgrep)
         ("M-g i" . consult-imenu))
  :init
  (setq xref-show-xrefs-function #'consult-xref
        xref-show-definitions-function #'consult-xref))
(use-package embark
  :bind (("C-." . embark-act) ("C-;" . embark-dwim)))
(use-package embark-consult
  :after (embark consult)
  :hook (embark-collect-mode . consult-preview-at-point-mode))

(use-package corfu
  :custom (corfu-auto t) (corfu-cycle t)
  :config (global-corfu-mode 1))
(use-package corfu-popupinfo
  :after corfu
  :config (corfu-popupinfo-mode 1))
;; 语言模式优先，文件名和缓冲区单词作为后备。
(use-package cape
  :init
  (add-hook 'completion-at-point-functions #'cape-file 80)
  (add-hook 'completion-at-point-functions #'cape-dabbrev 90))
(use-package tempel
  :bind (("M-+" . tempel-complete) ("M-*" . tempel-insert))
  :init (setq tempel-path (locate-user-emacs-file "templates")))

(provide 'setup-completion)
