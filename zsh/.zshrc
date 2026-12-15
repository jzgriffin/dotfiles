# Locally-customized zshrc prefix
[[ -f ~/.zshrc.pre.local ]] && source ~/.zshrc.pre.local

# Modules
autoload -Uz compinit promptinit colors
compinit
promptinit
colors

# History
setopt -hg
setopt inc_append_history_time
setopt extended_history
HISTSIZE=32768
SAVEHIST=32768
HISTFILE=~/.zsh_history
LESSHISTFILE=/dev/null

# fzf configuration
export FZF_DEFAULT_COMMAND='rg --files'

# Piping aliases
alias -g G='| grep'
alias -g E='| egrep'
alias -g L="| $PAGER"

# Color aliases
alias grep='grep --color=auto'
alias egrep='egrep --color=auto'
if [[ "$(uname -s)" == "Darwin" || "$(uname -s)" =~ "BSD" ]]; then
    alias ls='ls -G'
else
    [[ -f $XDG_DATA_HOME/dircolors/lscolors.sh ]] && source $XDG_DATA_HOME/dircolors/lscolors.sh
    alias ls='ls --color=auto'
fi

# Convenience aliases
alias ll='ls -l'
alias la='ls -a'
alias l='ls -la'
alias du='du -h'
alias df='df -h'
alias rtree='rg --files | tree --fromfile'

# Rust aliases
alias cf='cargo fmt'
alias cfb='cf && cargo build'
alias cfbt='cfb && cargo test'
alias cfbr='cfb && cargo run'
alias cfbtr='cfbt && cargo run'

# Functions
fpath+=~/.zsh_functions

take() {
    mkdir -p $1 && cd $1
}

# ~/Projects/<dir> <-> ~/Workflows/<dir>
cdw() {
    local name=${PWD##*/}
    case "$PWD" in
        ~/Projects/*)
            [ -d ~/Workflows/$name ] && cd ~/Workflows/$name || cd ;;
        ~/Workflows/*)
            [ -d ~/Projects/$name ] && cd ~/Projects/$name || cd ;;
        *) cd ;;
    esac
}

user-ssh-agent() {
    export SSH_AUTH_SOCK=~/.ssh/ssh-agent.sock
    ssh-add -l 2>/dev/null >/dev/null
    [ $? -ge 2 ] && ssh-agent -a "$SSH_AUTH_SOCK" >/dev/null
}

# Prompts
# Enable Starship if installed
if [[ -x "$(which starship)" && "$enable_starship" != "NO" ]]; then
    eval "$(starship init zsh)"
else
    prompt_prefix=""
    if [[ "$simple_prompt" != "YES" ]]; then
        prompt_prefix="%{$fg[blue]%}%n%{$reset_color%}@%{$fg[red]%}%m%{$reset_color%}:"
    fi
    PROMPT="$prompt_prefix%{$fg_bold[white]%}%~%{$reset_color%}\$ "
fi

# Locally-customized zshrc
[[ -f ~/.zshrc.local ]] && source ~/.zshrc.local

# Must come last!

_plugin_path="$XDG_DATA_HOME/zsh/zsh-autosuggestions/zsh-autosuggestions.zsh"
if [[ -f "$_plugin_path" ]]; then
    source "$_plugin_path"

    # Use the same mapping to accept or cancel suggestion as in Vim
    bindkey '^y' autosuggest-accept
    bindkey '^e' autosuggest-clear
fi

_plugin_path="$XDG_DATA_HOME/zsh/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"
[[ -f "$_plugin_path" ]] && source "$_plugin_path"
