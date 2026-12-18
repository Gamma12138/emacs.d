;;; early-init.el --- 启动前的界面设置 -*- lexical-binding: t; -*-

;; 在 init.el 中统一激活软件包，避免重复初始化。
(setq package-enable-at-startup nil
      inhibit-startup-screen t)
(menu-bar-mode -1)
(when (fboundp 'tool-bar-mode) (tool-bar-mode -1))
(when (fboundp 'scroll-bar-mode) (scroll-bar-mode -1))
