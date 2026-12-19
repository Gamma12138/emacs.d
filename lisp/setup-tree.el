;;; setup-tree.el --- 手动切换项目文件树 -*- lexical-binding: t; -*-

(require 'setup-ui)

(defvar treemacs--find-user-project-functions)
(defvar treemacs-nerd-icons-tab)

(defun my-tree-root ()
  "Return the project root for local files and Dired, ignoring utility buffers."
  (when (and (or buffer-file-name (derived-mode-p 'dired-mode))
             (not (file-remote-p default-directory)))
    (let ((project (project-current)))
      (directory-file-name
       (file-truename
        (or (and project (project-root project))
            (locate-dominating-file default-directory "go.mod")
            default-directory))))))

(defun my-toggle-tree ()
  "Toggle the project tree, focusing the current file on open."
  (interactive)
  (require 'treemacs)
  (if (treemacs-get-local-window)
      (treemacs)
    ;; 从启动页等非文件缓冲区手动打开时，使用当前目录。
    (let ((treemacs--find-user-project-functions
           '(my-tree-root treemacs--current-directory-project-function)))
      (save-selected-window
        (treemacs-add-and-display-current-project-exclusively))
      (when buffer-file-name
        (treemacs-find-file))
      (when-let* ((tree (treemacs-get-local-window)))
        (select-window tree)))))

(use-package treemacs
  :defer t
  :init
  (keymap-global-set "C-c s" #'my-toggle-tree)
  ;; 单项目视图只保存在内存中，避免覆盖旧的多项目工作区。
  (setq treemacs-persist-file nil
        treemacs-position 'left
        treemacs-width 32
        treemacs-indent-guide-style 'line
        treemacs-default-visit-action 'treemacs-visit-node-no-split)
  :config
  (when (and (my-icons-p) (require 'treemacs-nerd-icons nil t))
    (treemacs-nerd-icons-config)
    (treemacs-define-custom-icon
     (concat " " treemacs-nerd-icons-tab (nerd-icons-icon-for-file "main.go"))
     "go.mod" "go.sum" "go.work"))
  (keymap-set treemacs-mode-map "<mouse-1>" #'treemacs-single-click-expand-action)
  (treemacs-indent-guide-mode 1)
  (setq treemacs--find-user-project-functions '(my-tree-root))
  (treemacs-follow-mode 1)
  (treemacs-project-follow-mode 1)
  (treemacs-filewatch-mode 1)
  (treemacs-git-mode 'deferred))

(provide 'setup-tree)
