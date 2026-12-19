;;; setup-org.el --- 写作、任务和快速记录 -*- lexical-binding: t; -*-

(defun my-org-inhibit-pair (original char)
  "Keep `<' unpaired in Org buffers so `<s' structure templates work cleanly."
  (or (eq char ?<) (funcall original char)))

(defun my-org-writing ()
  "Enable soft line wrapping and `<' pairing exclusion for Org writing."
  (visual-line-mode 1)
  (add-function :around (local 'electric-pair-inhibit-predicate)
                #'my-org-inhibit-pair))

(use-package org
  :bind (("C-c a" . org-agenda)
         ("C-c c" . org-capture)
         ("C-c o" . org-store-link))
  :hook (org-mode . my-org-writing)
  :init
  ;; 个人数据与配置仓库分开；保留 C-c l 给 Eglot。
  (setq org-directory (expand-file-name "~/org/")
        org-agenda-files (list org-directory)
        org-default-notes-file (expand-file-name "inbox.org" org-directory))
  :config
  (make-directory org-directory t)
  (setq org-startup-indented t
        org-hide-emphasis-markers t
        org-pretty-entities t
        org-return-follows-link t
        org-src-fontify-natively t
        org-src-tab-acts-natively t
        org-src-content-indentation 0
        org-todo-keywords '((sequence "TODO(t)" "NEXT(n)" "WAIT(w)" "|"
                                      "DONE(d)" "CANCELLED(c)"))
        org-log-done 'time
        org-agenda-start-on-weekday 1
        org-agenda-span 'week
        org-agenda-window-setup 'current-window
        org-capture-templates
        '(("t" "任务" entry (file+headline "inbox.org" "任务")
           "* TODO %?\n%U\n%i")
          ("n" "笔记" entry (file+headline "notes.org" "笔记")
           "* %?\n%U\n%i\n%a")
          ("j" "日记" entry (file+olp+datetree "journal.org")
           "* %<%H:%M> %?\n%i")))
  ;; 使用内置结构模板，保留 Babel 执行前的确认。
  (require 'org-tempo))

(provide 'setup-org)
