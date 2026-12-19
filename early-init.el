;;; early-init.el --- 启动前的界面设置 -*- lexical-binding: t; -*-

(defvar native-comp-async-report-warnings-errors)

;; 启动阶段暂缓 GC，初始化完成后恢复为现代内存基线。
(setq gc-cons-threshold most-positive-fixnum
      read-process-output-max (* 1024 1024)
      frame-inhibit-implied-resize t
      native-comp-async-report-warnings-errors 'silent)
(add-hook 'emacs-startup-hook
          (lambda () (setq gc-cons-threshold (* 16 1024 1024))))

;; 在 init.el 中统一激活软件包，避免重复初始化。
(setq package-enable-at-startup nil
      inhibit-startup-screen t)
(menu-bar-mode -1)
(when (fboundp 'tool-bar-mode) (tool-bar-mode -1))
(when (fboundp 'scroll-bar-mode) (scroll-bar-mode -1))
