# 仅供合并的交互式配置。先在登录环境中初始化 Homebrew（brew shellenv 会把补全目录加进 fpath）。
setopt INTERACTIVE_COMMENTS

autoload -Uz compinit && compinit
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'
zstyle ':completion:*' menu select

source "$HOMEBREW_PREFIX/share/zsh-autosuggestions/zsh-autosuggestions.zsh"
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=243'
eval "$(starship init zsh)"
if [[ -o interactive && -t 1 && $TERM_PROGRAM == iTerm.app && $ITERM_PROFILE == (Frosted|'Frosted EN') ]]; then
  source "$HOME/.config/iterm2/frosted-tabs.zsh"
fi
source "$HOMEBREW_PREFIX/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"
ZSH_HIGHLIGHT_STYLES[comment]='fg=8'
