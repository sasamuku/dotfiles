# Initialize sheldon plugin manager
eval "$(sheldon source)"

# Initialize completion system
autoload -Uz compinit && compinit

# Completion settings
setopt auto_menu
setopt auto_list
setopt list_packed
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Z}'

# Initialize starship prompt
eval "$(starship init zsh)"

# history
HISTFILE=$HOME/.zsh-history
HISTSIZE=100000
SAVEHIST=1000000
setopt inc_append_history
setopt share_history

# fzf
[ -f ~/.fzf.zsh ] && source ~/.fzf.zsh

# fzf options
export FZF_DEFAULT_OPTS='
  --height 40%
  --layout=reverse
  --border
  --preview-window=right:60%
  --bind ctrl-/:toggle-preview
'

# fzf history search with Ctrl+R (shows matching entries as you type)
export FZF_CTRL_R_OPTS="
  --preview 'echo {}'
  --preview-window down:3:wrap
  --bind 'ctrl-y:execute-silent(echo -n {2..} | pbcopy)+abort'
"

# cdr with fzf
if [[ -n $(echo ${^fpath}/chpwd_recent_dirs(N)) && -n $(echo ${^fpath}/cdr(N)) ]]; then
    autoload -Uz chpwd_recent_dirs cdr add-zsh-hook
    add-zsh-hook chpwd chpwd_recent_dirs
    zstyle ':completion:*' recent-dirs-insert both
    zstyle ':chpwd:*' recent-dirs-default true
    zstyle ':chpwd:*' recent-dirs-max 1000
    zstyle ':chpwd:*' recent-dirs-file "$HOME/.cache/chpwd-recent-dirs"
fi
function fzf-cdr () {
    local selected_dir="$(cdr -l | sed 's/^[0-9]\+ \+//' | fzf --prompt="cdr > " --query "$LBUFFER")"
    if [ -n "$selected_dir" ]; then
        BUFFER="cd `echo $selected_dir | awk '{print$2}'`"
        CURSOR=$#BUFFER
        zle reset-prompt
    fi
}
zle -N fzf-cdr
bindkey '^G' fzf-cdr

# Name the current Rex session after the Git repository.
if [[ -n ${REX_BLOCK:-} ]] && (( $+commands[rex] )); then
    _rex_rename_session() {
        local root
        root=$(git rev-parse --show-toplevel 2>/dev/null) || return 0
        rex session rename -- "${root:t}" >/dev/null
    }
    autoload -Uz add-zsh-hook
    add-zsh-hook chpwd _rex_rename_session
    _rex_rename_session
fi

# environment varibles
export CLICOLOR=1

# direnv
eval "$(direnv hook zsh)"

# alias
alias ls="ls -la -G"
alias showz="cat ~/.zshrc"
alias editz='$EDITOR ~/.zshrc'
alias sourcez="source ~/.zshrc"
alias be='bundle exec'
alias cl='claude'
alias cx='codex --ask-for-approval on-request -c approvals_reviewer=auto_review -c default_permissions=workspace-git -c '\''permissions.workspace-git={extends=":workspace",filesystem={":workspace_roots"={".git"="write"}}}'\'''
alias clf='CLAUDE_CODE_SUBAGENT_MODEL=claude-sonnet-5 claude --model claude-fable-5-1 --append-system-prompt "基本的にタスクや作業の実行は、適切な粒度で subagents に実行手順が明確な指示を与えて委譲すること。あなたは全体進行の俯瞰と立案を行う。自己判断による例外は認める"'
alias ccr='npx @sasazame/ccresume@latest'
alias lg='lazygit'

# 引数なしならカレントディレクトリを開く
v() { nvim "${@:-.}" }

# Android SDK
export ANDROID_HOME=$HOME/Library/Android/sdk
export PATH=$PATH:$ANDROID_HOME/emulator
export PATH=$PATH:$ANDROID_HOME/platform-tools

# Claude Code
export PATH="$HOME/.claude/local:$PATH"

# kiro
[[ "$TERM_PROGRAM" == "kiro" ]] && . "$(kiro --locate-shell-integration-path zsh)"

# mise
eval "$(mise activate zsh)"

# Worktrunk
eval "$(command wt config shell init zsh)"

# Load custom functions
if [[ -f "$HOME/.config/zsh/functions/ghq.zsh" ]]; then
    source "$HOME/.config/zsh/functions/ghq.zsh"
fi

if [[ -f "$HOME/.config/zsh/functions/yazi.zsh" ]]; then
    source "$HOME/.config/zsh/functions/yazi.zsh"
fi
if [[ -f "$HOME/.config/zsh/functions/codex.zsh" ]]; then
    source "$HOME/.config/zsh/functions/codex.zsh"
fi
export PATH="${AQUA_ROOT_DIR:-${XDG_DATA_HOME:-$HOME/.local/share}/aquaproj-aqua}/bin:$PATH"
export PATH="$HOME/.local/bin:$PATH"

alias claude-mem='bun "$HOME/.claude/plugins/marketplaces/thedotmack/plugin/scripts/worker-service.cjs"'
