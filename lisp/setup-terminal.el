;;; setup-terminal.el --- Eshell 与按项目复用的 Ghostel -*- lexical-binding: t; -*-

(defvar eshell-visual-commands)
(defvar project-find-functions)
(declare-function project-current "project" (&optional maybe-prompt directory))
(declare-function project-root "project" (project))

(use-package eshell :bind ("C-c e" . eshell))

;; 保留 Eshell 的 Lisp 环境，仅把交互式全屏程序交给终端模拟器。
(use-package ghostel-eshell
  :after em-term
  :config
  (dolist (command '("codex" "lazygit" "btop"))
    (add-to-list 'eshell-visual-commands command))
  (ghostel-eshell-visual-command-mode 1))

(defun my-terminal-setup ()
  "Configure terminal buffers to use the full window width cleanly."
  (setq-local tab-line-exclude t
              global-hl-line-mode nil)
  (tab-line-mode -1)
  (display-line-numbers-mode -1)
  (hl-line-mode -1))

(use-package ghostel
  :commands ghostel
  :hook (ghostel-mode . my-terminal-setup)
  :init
  (setq ghostel-shell (or (executable-find "zsh") shell-file-name)
        ghostel-project-buffer-scope 'identity))

(defun my-terminal-root ()
  "Return the project root for the current terminal or buffer."
  (or (and (derived-mode-p 'ghostel-mode)
           (alist-get 'project-root ghostel-identity))
      (when-let* ((project (project-current))) (project-root project))
      (and (not (file-remote-p default-directory))
           (locate-dominating-file default-directory "go.mod"))
      default-directory))

(defun my-project-terminal (&optional fresh)
  "Open a bottom project terminal, creating a new session when FRESH is non-nil."
  (interactive "P")
  (require 'project)
  (require 'ghostel-project)
  (let* ((root (file-name-as-directory (expand-file-name (my-terminal-root))))
         (default-directory root)
         ;; 仅在这次调用中把普通目录作为临时项目。
         (project-find-functions
          (append project-find-functions (list (lambda (dir) (cons 'transient dir)))))
         (display-buffer-overriding-action
          '((display-buffer-in-side-window)
            (side . bottom) (slot . 0) (window-height . 0.30))))
    (ghostel-project fresh)))

(defun my-new-terminal ()
  "Open a new Ghostel terminal for the current project."
  (interactive)
  (my-project-terminal t))

(defun my-toggle-terminal ()
  "Toggle visibility of the bottom Ghostel window for the current project."
  (interactive)
  (let* ((root (my-terminal-root))
         (window (seq-find
                  (lambda (w)
                    (and (eq (window-parameter w 'window-side) 'bottom)
                         (with-current-buffer (window-buffer w)
                           (and (derived-mode-p 'ghostel-mode)
                                (file-equal-p root (my-terminal-root))))))
                  (window-list nil 'nomini))))
    (if window (delete-window window) (my-project-terminal))))

(keymap-global-set "C-c t" #'my-toggle-terminal)
(keymap-global-set "C-c T" #'my-new-terminal)
(keymap-set project-prefix-map "t" #'my-project-terminal)

(provide 'setup-terminal)
