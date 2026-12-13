# 在 Starship 之后加载，复用它记录的耗时、退出码和 iTerm2 自带的 Shell Integration。
source /Applications/iTerm.app/Contents/Resources/iterm2_shell_integration.zsh

# Claude 原生安装的可执行文件以版本号命名，iTerm2 的 jobName 会取这个名字。
_frosted_claude_job() {
  emulate -L zsh
  local executable=${commands[claude]}
  [[ -n $executable ]] || return 0
  iterm2_set_user_var frostedClaudeJob "${executable:A:t}"
}

# 仅解析已分词的目标，既不展开命令中的变量，也不执行命令或读取 SSH 配置。
_frosted_ssh() {
  emulate -L zsh
  local OPTIND=1 OPTARG opt dest remote_label=远程
  [[ $1 == --no-shell-integration ]] && shift
  while getopts ':1246AaCfGgKkMNnqsTtVvXxYyZB:b:c:D:E:e:F:I:i:J:L:l:m:O:o:P:p:R:S:W:w:' opt; do
    case $opt in
      G|V|O|'?'|:) return 0 ;;
    esac
  done
  dest=${(Q)argv[OPTIND]}
  [[ -n $dest ]] || return 0
  dest=${dest#ssh://}
  dest=${dest##*@}
  dest=${dest%/}
  [[ $dest =~ '^[][[:alnum:]_.:%-]+$' ]] || dest=SSH
  iterm2_set_user_var frostedHost "$dest"
  iterm2_set_user_var frostedBranch ''
  typeset -g _frosted_remote=1
  [[ $ITERM_PROFILE == 'Frosted EN' ]] && remote_label=Remote
  printf '\e]21337;indicator=#9A65D8;status=%s;status-color=#9A65D8\a' "$remote_label"
}

_frosted_clear_status() {
  printf '\e]21337;indicator=;status=;status-color=;detail=\a'
}

_frosted_preexec() {
  emulate -L zsh
  if [[ -n $_frosted_result ]]; then
    _frosted_clear_status
    iterm2_set_user_var frostedResult ''
    unset _frosted_result
  fi
  # $2 包含展开后的别名。只保留程序名，参数与完整命令都不送入标签。
  local -a words=( ${(z)2} )
  [[ $words[1] == command ]] && shift words
  [[ $words[2] == '()' ]] && return 0
  typeset -g _frosted_cmd=${words[1]:t}
  case $_frosted_cmd in
    ssh|slogin|it2ssh) _frosted_ssh "${words[@]:1}" ;;
    claude) _frosted_claude_job ;;
  esac
}

_frosted_precmd() {
  emulate -L zsh
  local cmd=$_frosted_cmd
  unset _frosted_cmd
  if [[ -n $_frosted_remote ]]; then
    iterm2_set_user_var frostedHost ''
    _frosted_clear_status
    unset _frosted_remote
    return 0
  fi
  case $cmd in
    ''|ssh|it2ssh|slogin|claude|codex|vim|nvim|vi|nano|emacs|less|man|top|htop|tmux|zsh|bash) return 0 ;;
  esac
  (( STARSHIP_DURATION >= 30000 )) || return 0
  if [[ ! $cmd =~ '^[[:alnum:]_.+-]+$' ]]; then
    cmd=任务
    [[ $ITERM_PROFILE == 'Frosted EN' ]] && cmd=Task
  fi
  typeset -g _frosted_result="$cmd · $(( STARSHIP_DURATION / 1000 ))s"
  iterm2_set_user_var frostedResult "$_frosted_result"
  # iTerm2 在用户按键后把 done / error 转为空闲。
  if (( STARSHIP_CMD_STATUS == 0 )); then
    printf '\e]21337;indicator=#2C9440;status=done;status-color=#2C9440\a'
  else
    printf '\e]21337;indicator=#DC4558;status=error;status-color=#DC4558\a'
  fi
}

autoload -Uz add-zsh-hook
add-zsh-hook preexec _frosted_preexec
add-zsh-hook precmd _frosted_precmd
