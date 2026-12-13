# open-config

我的 macOS 终端配置。iTerm2 使用 Frosted（中文主配置）和 Frosted EN（默认启动，英文子配置），zsh 使用 Starship Brackets Mint 双行提示符。圆点绿色表示上一条命令成功，红色表示退出码非零。分支后的黄色标记表示工作区改动（如 `!3` 是 3 个文件已修改、`?1` 是 1 个未跟踪文件），用户名和主机名只在 SSH 或 root 时出现。Frosted 为全套 ANSI 0～15、选区、链接和搜索高亮配齐深浅两套配色并关闭粗体变亮，切换系统外观时提示符与丰富标签页状态文字自动换色，常用前景对比度均达到 WCAG AA 以上。Frosted 和 Frosted EN 共享 15% 透明度与 20 px 背景模糊。仓库只保存配置和说明。

## Frosted 丰富标签页

在菜单栏选择「Profiles（配置文件）→ Frosted EN」新开英文标签，按住 Option 选择可新开英文窗口。选 Frosted 打开中文标签。语言跟随当前会话的 Profile，中英文标签可以放在同一窗口。两版共享字体、配色、快捷键和启动目录，项目名、分支名和手动标题保留原文。

iTerm2 3.7.10 起，在「设置 → 配置文件 → Frosted → 窗口 → 丰富标签页内容」编辑顶部双行。现有窗口会热加载布局，已经运行 Starship 的会话在下次显示提示符时自动更新项目和分支。新开任一版本的标签后启用完整的 zsh 联动。保留单标签时隐藏标签栏的默认行为。

| 场景 | 第一行示例 | Frosted 第二行 | Frosted EN 第二行 |
| --- | --- | --- | --- |
| 仓库内任意子目录 | open-config　⎇ main | zsh | zsh |
| AI 等待操作 | open-config　⎇ main | codex 待确认 | codex Waiting |
| SSH 连接 | dev-box | ssh 远程 | ssh Remote |
| 长任务结束 | open-config　⎇ main | cargo · 42s 已完成 | cargo · 42s Done |

- 每次返回提示符时读取 Git 根目录和分支。未提交过的仓库显示分支，detached HEAD 显示短提交号，仓库外显示目录名。手动编辑的本地标题优先。Starship 通过两个定制模块更新标签，切出仓库会清空旧分支。在程序内部切换目录或分支，要等下次绘制提示符才会更新。
- 直接运行 `ssh`、`slogin` 或 `it2ssh` 时显示目标别名并隐藏本地分支，退出后恢复。动态传入的主机名只标 SSH。目标别名来自 zsh 的 preexec，未加载该配置的旧 shell 新发起的 SSH 只标记为远程会话。不连接服务器查询，也不在标签中显示用户名或其余参数。
- 直接在 iTerm2 中运行支持 OSC 7501 的 Codex CLI 或 Claude Code，第二行跟随程序上报的状态。运行 `claude` 或其别名时，根据本机命令实际指向的文件名把版本号显示为 `claude`。无需额外 hooks 或 Python API。普通 tmux 可能拦截状态序列。
- Cargo、Docker、Xcode 等常用构建命令运行 30 秒后标为工作中。普通前台命令耗时达到 30 秒时，返回提示符后显示程序名、耗时和成功或失败状态，按键确认。SSH、AI 会话和常用交互程序单独处理。提醒只在标签内显示。

## 换机恢复

**换机时不要整份照搬配置。** 旧 Mac 上的目录和工具在新机上可能不存在。合并前先检查以下两处。

- 两个 Profile 共用启动目录。将 `$HOME` 占位符替换为你指定的工作目录绝对路径。未指定或目录不可用时，使用当前用户的主目录。
- 用新机的 `brew --prefix` 确认 Homebrew 位置，核实两个 zsh 插件文件可读、`starship` 命令可用，再合并加载语句。

可以把下面这段话交给新 Mac 上的 AI Agent。

> 读取 johnsmzr/open-config 的 AGENTS.md，对照这台 Mac 的现状，逐项核对路径和依赖，备份后合并恢复 Frosted 和终端提示符。保留其他 Profile 和已有的个人 shell 设置。完成后说明改了什么、备份在哪里、哪些已经验证。

| 配置 | 用途 |
| --- | --- |
| [Frosted](iterm2/frosted.plist) | Frosted 主配置与继承它的 Frosted EN，含深浅配色、字体、模糊和快捷键 |
| [iTerm2 偏好](iterm2/preferences.json) | 启动配置、窗口边距、标签、鼠标和触控板手势 |
| [Starship](starship/starship.toml) | 当前提示符主题和 Frosted 项目、分支上报，另有三份[备用主题](starship/alternatives/) |
| [zsh](zsh/.zshrc) | 补全、交互式注释、自动建议、提示符和语法高亮的加载顺序，仅供合并 |
| [Frosted 标签联动](zsh/frosted-tabs.zsh) | 放在 `~/.config/iterm2/frosted-tabs.zsh`，由交互式 zsh 在 Starship 之后加载 |

Frosted 快照来自 iTerm2 3.7.10，已经展开继承的配色。没有收录 Default、完整的个人 shell 文件、历史记录、凭据或应用授权。

## 更新备份

> 按 open-config 的 AGENTS.md，把本机调好的终端配置同步回仓库。仅更新有变化的配置，审查隐私并验证后提交推送。
