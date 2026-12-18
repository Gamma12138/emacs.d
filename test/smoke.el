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
