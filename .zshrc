
PATH="${ASDF_DATA_DIR:-$HOME/.asdf}/shims:$PATH"
PATH="$HOME/.local/bin:$PATH"
PATH="$HOME/.local/bin/nvim/bin:$PATH"
export PATH

export ZSH="$HOME/.oh-my-zsh"

ZSH_THEME="robbyrussell"
plugins=(
	docker-compose
  git
  zsh-autosuggestions
  zsh-syntax-highlighting
)
fpath+=${ZSH_CUSTOM:-${ZSH:-~/.oh-my-zsh}/custom}/plugins/zsh-completions/src
fpath+=${ASDF_DATA_DIR:-$HOME/.asdf}/completions
autoload -U compinit && compinit

source $ZSH/oh-my-zsh.sh

[ -f ~/.fzf.zsh ] && source ~/.fzf.zsh

#
# SPECIAL LINUX VARIABLES
#

export EDITOR=nvim

#
# COMMANDS
#

# Edit open command line in $EDITOR
autoload -Uz edit-commamnd-line
zle -N edit-command-line
bindkey '^X^e' edit-command-line

# Tab to autocomplete
bindkey '^I' autosuggest-accept

# Keybinds

alias lg=lazygit
alias nv=nvim
alias q=exit

# https://github.com/asdf-community/asdf-golang?tab=readme-ov-file#use
. ${ASDF_DATA_DIR:-$HOME/.asdf}/plugins/golang/set-env.zsh

# Alias AWS Login follow project
 alias mtmlprod="aws sso login --profile mtmlproduction"
 alias mtmlstg="aws sso login --profile mtmlstaging"

