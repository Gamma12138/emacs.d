;;; smoke.el --- 安装后的基本检查 -*- lexical-binding: t; -*-

(require 'ert)

(ert-deftest setup-packages-ready ()
  (should-not (seq-remove #'package-installed-p my-packages))
  (should (and global-corfu-mode corfu-popupinfo-mode vertico-mode
               marginalia-mode global-diff-hl-mode which-key-mode)))

(ert-deftest setup-file-modes ()
  ;; 只测模式与高亮，不在测试时拉起外部进程。
  (cl-letf (((symbol-function 'my-eglot-maybe-start) #'ignore))
    (dolist (pair '(("el" . emacs-lisp-mode) ("lisp" . lisp-mode)
                    ("rs" . rust-ts-mode) ("go" . go-ts-mode)
                    ("c" . c-ts-mode) ("zig" . zig-mode)))
      (with-temp-buffer
        (setq buffer-file-name (concat "/tmp/example." (car pair)))
        (set-auto-mode)
        (should (eq major-mode (cdr pair)))
        (font-lock-ensure)
        (when (derived-mode-p 'emacs-lisp-mode 'lisp-mode)
          (should (and paredit-mode rainbow-delimiters-mode)))
        (when (memq major-mode treesit-enabled-modes)
          (should (treesit-parser-list)))))))

(ert-deftest setup-org-capture ()
  "用临时目录验证任务捕获和议程，避免写入个人笔记。"
  (require 'org)
  (require 'org-capture)
  (let* ((org-directory (make-temp-file "org-test-" t))
         (org-agenda-files (list org-directory))
         (file (expand-file-name "inbox.org" org-directory)))
    (unwind-protect
        (save-window-excursion
          (org-capture nil "t")
          (insert "测试任务")
          (org-capture-finalize)
          (should (member file (org-agenda-files)))
          (with-current-buffer (find-file-noselect file)
            (should visual-line-mode)
            (goto-char (point-min))
            (should (search-forward "** TODO 测试任务" nil t))
            (should (equal (org-get-todo-state) "TODO"))))
      (when-let* ((buf (get-file-buffer file))) (kill-buffer buf))
      (delete-directory org-directory t))))
