# Emacs 配置

面向启用 Tree-sitter 的 Emacs 31.1，默认使用 Tokyo Night 深色主题。图形界面的 Dashboard 使用 Emacs 自带的桌面图标。项目管理、语言服务、诊断、文件管理和终端都使用 Emacs 内置功能。

## 启动

将仓库放在 `~/.config/emacs/` 后运行 `emacs` 或 `emacs -nw`。若已有传统配置，可在仓库根目录执行 `emacs --init-directory="$PWD"` 显式指定路径。

首次交互启动会通过 package.el 从 GNU ELPA、NonGNU ELPA 和 MELPA 安装扩展。网络中断或新增依赖后，执行 `M-x my-install-packages` 并重启。升级可用 `M-x list-packages`，按 `U` 标记升级，再按 `x` 确认。

- 执行 `M-x my-install-grammars` 安装缺失的 Rust、Go、C 语法库，需要 Git、C/C++ 编译器和 GitHub 网络访问。重开源文件生效。
- 图形界面优先使用 [Maple Mono NF CN](https://github.com/subframe7536/maple-font/releases)。安装 `MapleMono-NF-CN.zip` 中的字体并重启 Emacs 即可。终端字体由终端模拟器控制。
- 图形界面可执行 `M-x nerd-icons-install-fonts` 安装图标字体并重启。终端默认使用文字。
- 全文检索需要 ripgrep。可用 `M-: (executable-find "rg")` 检查 Emacs 的搜索路径。

## 开发环境

| 文件 | 主模式 | 外部程序 |
| --- | --- | --- |
| .rs | rust-ts-mode | rust-analyzer，可用 `rustup component add rust-analyzer` 安装 |
| .go | go-ts-mode | gopls |
| .c | c-ts-mode | clangd |
| .zig | zig-mode | zls |
| .lisp | lisp-mode | SBCL，执行 `M-x sly` 连接 |
| .el | emacs-lisp-mode | 内置 IELM |

前四种模式打开本地文件时会尝试启动可用的语言服务器。Eglot 负责连接，并将结果交给 Flymake、Eldoc、Xref 和 Corfu。安装服务器后可执行 `M-x eglot`。Dape 调试另需对应适配器，例如 Go 的 Delve 或 C 和 Rust 的 lldb-dap。

## 常用操作

| 按键 | 操作 |
| --- | --- |
| C-x p p / C-x p f | 切换项目 / 查找项目文件 |
| C-x d / C-c s / C-c e | Dired / Speedbar / Eshell |
| C-s / C-x b / C-c r | 搜索当前缓冲区 / 切换缓冲区 / 全文检索 |
| C-. / C-; | Embark 动作菜单 / 默认动作 |
| M-. / M-, | 跳到定义 / 返回 |
| C-c l r / C-c l a / C-c l f | 重命名 / 代码操作 / 格式化 |
| C-c ! / M-g n / M-g p | 诊断列表 / 下一个问题 / 上一个问题 |
| C-x g / C-c d | Magit 状态 / Dape 调试 |
| M-+ / M-* | 补全模板 / 选择模板 |
| C-c i / C-x C-e | 打开 IELM / 求值前一个表达式 |

## 修改与验证

`early-init.el` 处理启动界面，`init.el` 按顺序加载下列模块。扩展、编译缓存、语法库、运行记录和 Customize 写入的 `custom.el` 均由 Git 忽略。

| lisp/ 下的模块 | 职责 |
| --- | --- |
| setup-packages.el | 软件源、依赖清单、安装命令 |
| setup-core.el | 历史、备份、项目、目录、终端和按键提示 |
| setup-ui.el | 主题、状态栏、图标和启动页 |
| setup-fonts.el | 图形窗口的中英文等宽字体 |
| setup-completion.el | 小缓冲区、正文补全和仓库根目录的 templates |
| setup-dev.el | 语法库、语言服务、调试与 Git 差异标记 |
| setup-lisp.el | Paredit、彩色括号、IELM 和 SLY |

安装扩展和语法库后，在仓库根目录执行以下命令检查依赖、模式选择和解析器。测试不会启动语言服务器。

```sh
emacs -Q --batch -l early-init.el -l init.el -l test/smoke.el -f ert-run-tests-batch-and-exit
```

## 许可

本配置采用 [GNU GPL v3.0 或更新版本](LICENSE)。第三方扩展各自遵循其原有许可证。
