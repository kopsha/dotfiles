export PATH=$HOME/.local/bin:/opt/homebrew/bin:$PATH
export ZSH="$HOME/.oh-my-zsh"
export ARCHFLAGS="-arch $(uname -m)"

ZSH_THEME="robbyrussell"

CASE_SENSITIVE="true"
HYPHEN_INSENSITIVE="true"
DISABLE_AUTO_TITLE="true"

HIST_STAMPS="yyyy-mm-dd"

# Uncomment one of the following lines to change the auto-update behavior
# zstyle ':omz:update' mode disabled  # disable automatic updates
# zstyle ':omz:update' mode auto      # update automatically without asking
# zstyle ':omz:update' mode reminder  # just remind me to update when it's time

# Uncomment the following line to change how often to auto-update (in days).
# zstyle ':omz:update' frequency 13

plugins=(git virtualenv)
source $ZSH/oh-my-zsh.sh

# setup fzf
case $OSTYPE in
    linux*)
        source /usr/share/fzf/shell/key-bindings.zsh
	;;
    darwin*)
        source <(fzf --zsh)
	;;
    *)
        printf "The $OSTYPE is not supported.\n"
	;;
esac

# User configuration
export LANG=en_US.UTF-8
alias vim="nvim"
alias pd="cd ~/proj/"
alias wd="cd ~/work/"

# Preferred editor for local and remote sessions
if [[ -n $SSH_CONNECTION ]]; then
  export EDITOR="vim"
else
  export EDITOR="nvim"
fi

# NOTE: fuck Anthropic
set -o allexport
source "$HOME/.secrets"
set +o allexport

export ANTHROPIC_AUTH_TOKEN
export ANTHROPIC_BASE_URL="https://athena.kfplc.com/access/api/anthropic"
# using the kingfisher-signed certificate available at https://gitlab.kfplc.com/group-data-science/platforms/reality/-/blob/primary/certs/kfplc-root-v2-ca1.crt
if [[ -f "$HOME/kfplc-root-v2-ca1.crt" ]]; then
    export NODE_EXTRA_CA_CERTS="$HOME/kfplc-root-v2-ca1.crt"
fi
# Optional: disable experimental betas which may not be supported by athena-access
export CLAUDE_CODE_DISABLE_EXPERIMENTAL_BETAS=1

# NOTE: fuck NVM
export NVM_LAZY_LOAD=true
export NVM_DIR="$HOME/.nvm"
[ -s "/opt/homebrew/opt/nvm/nvm.sh" ] && \. "/opt/homebrew/opt/nvm/nvm.sh"  # This loads nvm
[ -s "/opt/homebrew/opt/nvm/etc/bash_completion.d/nvm" ] && \. "/opt/homebrew/opt/nvm/etc/bash_completion.d/nvm"  # This loads nvm bash_completion

