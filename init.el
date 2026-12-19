;;; init.el --- Emacs 31 配置入口 -*- lexical-binding: t; -*-

(add-to-list 'load-path (locate-user-emacs-file "lisp"))
(setq custom-file (locate-user-emacs-file "custom.el"))
(load custom-file 'noerror 'nomessage)

(require 'setup-packages)
;; 仅在首次交互启动时联网。离线失败可手动重试。
(unless (or noninteractive package-archive-contents
            (file-exists-p (expand-file-name "archives" package-user-dir)))
  (my-install-packages))

(require 'setup-core)
(require 'setup-ui)
(require 'setup-fonts)
(require 'setup-tabs)
(require 'setup-tree)
(require 'setup-terminal)
(require 'setup-completion)
(require 'setup-dev)
(require 'setup-lisp)
(require 'setup-org)
