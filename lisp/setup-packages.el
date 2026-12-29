;;; setup-packages.el --- 软件源与依赖安装 -*- lexical-binding: t; -*-

(require 'package)
(add-to-list 'package-archives '("melpa" . "https://melpa.org/packages/") t)
(package-initialize)
(require 'use-package)

;; popupinfo 随 Corfu 发布。内置包由 Emacs 自己管理。
(defconst my-packages
  '(;; 界面、启动页与工作区（setup-ui / setup-tree / setup-terminal）
    tokyo-night          ; 深色主题
    doom-modeline        ; 状态栏
    nerd-icons           ; 图标字体支持
    dashboard            ; 启动页
    treemacs             ; 项目文件树
    treemacs-nerd-icons  ; Treemacs 图标主题
    ghostel              ; 原生终端模拟器

    ;; 小缓冲区补全与检索（setup-completion）
    vertico              ; 纵向候选列表
    orderless            ; 无序分段匹配
    marginalia           ; 候选元信息注解
    consult              ; 搜索、跳转与预览
    embark               ; 上下文动作菜单
    embark-consult       ; Embark 与 Consult 集成

    ;; 正文补全与模板（setup-completion）
    corfu                ; 行内补全弹窗
    cape                 ; 扩展补全后端
    tempel               ; 轻量代码模板

    ;; 开发、Git 与调试（setup-dev）
    magit                ; Git 客户端
    diff-hl              ; 边栏 Git 变更标记
    dape                 ; DAP 调试器
    zig-mode             ; Zig 主模式

    ;; Lisp、Clojure 与 Racket（setup-lisp）
    paredit              ; S-表达式结构编辑
    rainbow-delimiters   ; 嵌套括号着色
    sly                  ; Common Lisp 交互环境
    racket-mode          ; Racket 编辑与 REPL
    clojure-ts-mode      ; Clojure/ClojureScript 主模式
    cider)               ; Clojure/ClojureScript 交互环境
  "Third-party packages installed and managed by `my-install-packages'.")

(defun my-install-packages ()
  "Refresh package archives and install any missing entries in `my-packages'."
  (interactive)
  (let ((missing (seq-remove #'package-installed-p my-packages)))
    (when missing
      (package-refresh-contents)
      (dolist (pkg missing)
        (condition-case err
            (package-install pkg)
          (error (display-warning 'setup-packages
                                  (format "%s: %s" pkg (error-message-string err)))))))))

(provide 'setup-packages)
