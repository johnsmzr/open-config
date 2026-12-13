# open-config

维护纯配置和说明，不添加安装、恢复、导出或测试脚本。只管理 Frosted 及其英文子配置 Frosted EN。开始前读 README.md 和 TASK_PROGRESS.md，确认方向是「仓库 → 本机」还是「本机 → 仓库」。只要求对照时报告差异即可。

## 从仓库恢复到 Mac

**不要把旧机配置整份照搬到新机。** 逐项核实路径和依赖，按目标机实际位置调整。汇报替换或跳过的项。

1. **盘点**。查 iTerm2 的实际偏好来源、动态配置目录、当前启动 Profile、Homebrew 前缀、zsh 启动文件和 Starship 配置路径。检查自定义偏好目录、符号链接、ZDOTDIR、STARSHIP_CONFIG 和 XDG_CONFIG_HOME。按实际生效位置合并，避免写到无效副本。没有差异就跳过。
2. **备份**。在仓库外新建仅当前用户可读的时间戳目录，保存将修改的文件、原始 iTerm2 偏好和新增路径清单。不要关闭用户的终端会话。需要退出 iTerm2 才能安全写入时先让用户保存工作并退出，其他能完成的部分继续。
3. **依赖**。仅补齐缺项。Homebrew cask 为 iterm2 和 font-jetbrains-mono-nerd-font，formula 为 starship、zsh-autosuggestions、zsh-syntax-highlighting。iTerm2 应安装到 /Applications。
4. **Frosted**。将 iterm2/frosted.plist 作为 JSON 读取，目标为 `~/Library/Application Support/iTerm2/DynamicProfiles/frosted.plist`。保留 `Custom Directory = Yes`。仅在目标副本中将 `Working Directory` 的 `$HOME` 占位符替换为用户指定的工作目录绝对路径。若未指定、目录不存在或不可进入，使用新机主目录，不创建空目录。按 Guid 定位已有项，避免重复定义或覆盖其他 Profile。同名不同 Guid 或同 Guid 不同名时先核清冲突。先合并 Frosted，再按同一文件中的 Guid 添加或更新 Frosted EN。英文版只保留 Name、Guid、Dynamic Profile Parent GUID 和 Dynamic Profile Parent Name，父项指向 Frosted。无需创建、导入、修改或删除 Default。合并触发器时只维护本仓库的长任务状态规则，保留其他规则。
5. **全局偏好**。将 iterm2/preferences.json 的键逐项合并到 com.googlecode.iterm2，保留值类型，PointerActions 按手势键合并。Default Bookmark Guid 指向 Frosted EN。保留其他偏好和 New Bookmarks，让 iTerm2 从动态文件加载 Frosted。不要用这份局部 JSON 替换整个偏好域。
6. **提示符**。把 starship/starship.toml 合并到生效配置（通常为 ~/.config/starship.toml），保留无关自定义项。默认跳过 alternatives。确认登录环境已加载实际 Homebrew 的 shellenv，用 `brew --prefix` 核对 `$HOMEBREW_PREFIX`，确认插件文件可读、Starship 可执行，先用 `compaudit` 确认没有不安全目录，再按 zsh/.zshrc 合并到交互式配置，保留原有 PATH、别名和函数。compinit 放在 brew shellenv 之后、自动建议之前，Starship 只初始化一次，语法高亮最后加载，保留自动建议（`fg=243`）与注释（`fg=8`）配色。
7. **丰富标签页**。保留顶部双行，首行是项目与分支，次行是任务与状态。要求 iTerm2 3.7.10 或更高，核实应用内的 `Contents/Resources/iterm2_shell_integration.zsh` 可读。同步 Starship 顶层 format 中的两个 Frosted 模块引用和对应的 custom 表，保持项目在分支之前。控制序列只写在静态格式中，模块输出仅传 Base64，保留默认转义。把 zsh/frosted-tabs.zsh 放到 `~/.config/iterm2/frosted-tabs.zsh`，按 zsh/.zshrc 在 Starship 之后仅对 Frosted、Frosted EN 加载。共享模板按会话 profileName 选择语言，zsh 和 Starship 精确匹配这两个名称。使用 CLI 自带的 OSC 7501，不为此修改个人 AI 客户端配置。改长任务阈值时同步更新 Profile 的秒数和 zsh 的毫秒数。

## 验证与回退

- 后台解析 JSON 和 TOML，用 zsh -n 检查合并后的启动文件。确认字体和插件可用，并用 Starship 渲染提示符。再次比对，确认没有重复初始化。
- 用隔离的交互式 zsh 核对 Git 子目录、SSH 进入和退出、长任务成功和失败。另在已启动的 Starship 会话中替换主题，确认切换目录后能更新项目和清除旧分支。只传入测试参数，无需连接远端。iTerm2 的状态触发器参数含 U+0001 分隔符，用 Python 读取偏好前先将 `defaults export com.googlecode.iterm2 -` 管道传给 `plutil -convert binary1 -o - -- -`。
- 回读偏好核对启动 Guid、全局键和未修改的其他 Profile。验证英文版继承主配置，分别检查两个 Profile 的标签文案。Frosted 应为 JetBrains Mono Nerd Font 14 pt、1.1 倍行距、连字、15% 透明度、20 px 背景模糊（`Blur Radius = 20`，不含死键 `BlurRadius`/`Use Transparency`）、关闭 `Use Bright Bold` 和 8 个编辑快捷键。全局 Normal Font 与 Profile 字号不同，分别保留。
- 汇报差异、备份位置和验证范围。未经允许不开窗口或截图。应用尚未重新加载时，明确标注实际显示未验证。需要回退时恢复原文件和原偏好，仅清理由本次操作新增且尚未被用户改动的文件。

## 从本机更新仓库

- 从生效偏好中的 New Bookmarks 提取唯一的 Frosted，展开继承值。移除动态文件绝对路径、动态缓存标记、父配置引用和无关描述，将 Working Directory 规范为 `$HOME`，同步更新恢复说明中的启动目录选择规则。保留 Frosted EN 的四项子配置定义，不将其继承的字段复制第二份。全局只同步 preferences.json 已列出的键，确保启动 Guid 与本机默认 Frosted/Frosted EN 一致。
- 同步当前主题。备用主题仅在明确要求时更新。zsh 只保留注释选项、补全、插件、提示符和 Frosted 标签配置。逐项检查差异，排除个人路径、主机名、密钥、历史、授权、私人命令及未经审查的触发器或快捷键文本。不要暂存整份系统偏好或个人启动文件。
- 在后台检查文件语法、引用关系和差异。更新 TASK_PROGRESS.md，署名实际模型，提交并推送到 origin，核对远端提交。未经用户要求不改变仓库可见性。
