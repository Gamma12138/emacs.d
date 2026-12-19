;;; setup-tree.el --- 手动切换项目文件树 -*- lexical-binding: t; -*-

(require 'setup-ui)

(defun my-toggle-tree ()
  "切换左侧文件树，打开时定位当前文件，保留已有工作区项目。"
  (interactive)
  (require 'treemacs)
  (if (treemacs-get-local-window)
      (treemacs)
    ;; 没有 Git 仓库时，Go 子目录也应从模块根目录展开。
    (let ((default-directory
           (or (and (not (file-remote-p default-directory))
                    (locate-dominating-file default-directory "go.mod"))
               default-directory)))
      (save-selected-window
        (treemacs-add-and-display-current-project))
      (when buffer-file-name
        (save-selected-window (treemacs-find-file))))))

(use-package treemacs
  :defer t
  :init
  (keymap-global-set "C-c s" #'my-toggle-tree)
  (setq treemacs-position 'left
        treemacs-width 32
        treemacs-indentation-string " "
        treemacs-indent-guide-style 'line
        treemacs-default-visit-action 'treemacs-visit-node-no-split)
  :config
  (when (and my-icons-p (require 'treemacs-nerd-icons nil t))
    (treemacs-nerd-icons-config)
    (treemacs-define-custom-icon
     (concat " " treemacs-nerd-icons-tab (nerd-icons-icon-for-file "main.go"))
     "go.mod" "go.sum" "go.work"))
  (keymap-set treemacs-mode-map "<mouse-1>" #'treemacs-single-click-expand-action)
  (treemacs-indent-guide-mode 1)
  (treemacs-follow-mode 1)
  (treemacs-filewatch-mode 1))

(provide 'setup-tree)
