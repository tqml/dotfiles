setopt prompt_subst
#autoload bashcompinit && bashcompinit

HISTFILE="$HOME/.zsh_history"
[ -f "$HISTFILE" ] || touch "$HISTFILE"
HISTSIZE=50000
SAVEHIST=50000
setopt HIST_REDUCE_BLANKS  # remove unnecessary blanks
setopt EXTENDED_HISTORY  # record command start time
setopt appendhistory
export HISTORY_IGNORE="(l|l *|ls|ls *|cd|cd ..*|cd -|z *|pwd|exit)"


export EDITOR=code


# %%---------------------------------------------- 
# GIT
# -------------------------------------------------- 


function git_worktree() {
    # Usage: git_worktree <branch_name>
    # Automatically does the following
    # 1. creates the branch
    # 2. creates a worktree for the branch at directory <REPO_ROOT>/../<REPO_NAME>-worktrees/<branch_name_normalized>
    # 3. checks out the branch in the worktree
    # 4. cd's into the worktree directory
    # 5. runs `pnpm install` if a pnpm-lock.yaml is present

    local branch_name="$1"
    local repo_root=$(git rev-parse --show-toplevel)
    local repo_name=$(basename "$repo_root")
    local worktree_base_dir="$repo_root/../${repo_name}-worktrees"
    local worktree_dir="$worktree_base_dir/${branch_name//\//-}"  # replace / with - in branch name for directory name

    git branch "$branch_name"
    mkdir -p "$worktree_base_dir"
    git worktree add "$worktree_dir" "$branch_name"
    cd "$worktree_dir" || return 1

    if [[ -f "pnpm-lock.yaml" ]] && command -v pnpm >/dev/null 2>&1; then
        # --frozen-lockfile: install exactly what's locked from the local store,
        # skip dependency re-resolution (avoids rewriting the lockfile and
        # triggering avoidable downloads for a fresh worktree checkout)
        pnpm install --frozen-lockfile
    fi
}



# %%---------------------------------------------- 
# GITHUB
# -------------------------------------------------- 
export GITHUB_USER="tqml"





# --------------------------------------------------------
# -- HOMEBREW
# --------------------------------------------------------
# Find brew wherever this platform installed it (macOS Apple Silicon, macOS
# Intel, or Linuxbrew) and let it set up PATH/MANPATH/HOMEBREW_PREFIX etc.
for _brew_bin in /opt/homebrew/bin/brew /usr/local/bin/brew /home/linuxbrew/.linuxbrew/bin/brew; do
    if [ -x "$_brew_bin" ]; then
        eval "$("$_brew_bin" shellenv)"
        break
    fi
done
unset _brew_bin


ZSH_DOTENV_PROMPT=false
command -v starship &> /dev/null && eval "$(starship init zsh)"
command -v direnv &> /dev/null && eval "$(direnv hook zsh)"
command -v zoxide &> /dev/null && eval "$(zoxide init zsh)"
command -v mcfly &> /dev/null && eval "$(mcfly init zsh)"

# --------------------------------------------------------
# -- zsh Syntax Highlighting
# --------------------------------------------------------
ZSH_SYNTAX_HIGHLIGHTING_PLUGIN_PATH="${HOMEBREW_PREFIX:-/opt/homebrew}/opt/zsh-fast-syntax-highlighting/share/zsh-fast-syntax-highlighting/fast-syntax-highlighting.plugin.zsh"
test -e $ZSH_SYNTAX_HIGHLIGHTING_PLUGIN_PATH && source $ZSH_SYNTAX_HIGHLIGHTING_PLUGIN_PATH



# set an easier to get alias for zoxide on german keyboards
alias c=z
alias c="z"


# Check if EZA is installed (skipped in agent shells, they expect GNU ls flags/output)
if [[ -n $CLAUDECODE ]]; then
    :
elif command -v eza &> /dev/null; then
    alias ls="eza --icons --git"
    alias l="eza -l --icons --git -a"
    alias ll="eza -l --icons --git -a"
    alias lt="eza --tree --level=2 --long --icons --git"
    alias ltree="eza --tree --level=2  --icons --git"
else
    echo "EZA is not installed. Please install it using 'cargo install eza'"
fi
alias la="tree -L 2"

# Check if BAT is installed
if ! command -v bat &> /dev/null; then
    echo "BAT is not installed. Please install it using 'brew install bat'"
else
    alias cat="bat"
    alias less="bat"
    alias more="bat --style=plain --paging=always"
fi

# cd to the git repo root
alias cdr='cd "$(git rev-parse --show-toplevel)"'

alias weather="curl wttr.in/vie"
alias wsearch="web_search duckduckgo"

# Second Claude account: keeps its own config/auth dir separate from the default ~/.claude
alias claude2='CLAUDE_CONFIG_DIR="$HOME/.claude2" claude'

# ------------------
# -- Granted (assume)
# ------------------
# `assume` must be sourced, not exec'd, so it can export AWS credentials into
# the current shell instead of a throwaway subprocess whose env vars vanish
# on exit. See: https://docs.commonfate.io/granted/getting-started
command -v assume &> /dev/null && alias assume=". assume"

function q() {
    # quick one-off question, no chat session
    # usage: q "your question here"
    # or (without quotes) q your question here
    if [[ $(uname) == 'Darwin' ]]; then
        fm respond "$*"
    else
        claude -p "$*"
    fi
}



# Run a command with the given envvile
# Example: runenv .env.custom your_command arg1 arg2 
runenv() {
  local env_file="$1"
  shift
  env $(awk '!/^(#|$)/' "$env_file" | xargs) "$@"
}


# ------------------
# -- Homebrew
# ------------------

export HOMEBREW_CLEANUP_MAX_AGE_DAYS=7

# ------------------
# -- GPG
# ------------------

# https://cloudlumberjack.com/posts/github-signed-commits-macos/
# brew install gnupg pinentry-mac
export GPG_TTY=$(tty)
# FIXME: hangs shell startup (stale gnupg lock files) — disabled for now
# gpgconf --launch gpg-agent


# ------------------
# -- Julia
# ------------------

# -- Set number of threads to use for julia
#export JULIA_NUM_THREADS=$(nproc)

# Slow Julia / Script julia
alias sjulia="julia -O0 --compile=min --startup=no"
alias sysjulia="julia -O0 --compile=min --startup=no --project=@. --sysimage=JuliaSysimage.dylib --sysimage-native-code=yes"
export JULIA_EDITOR="code"

# Add ~/.julia/bin to PATH
if [ -d "$HOME/.julia/bin" ]; then
    export PATH="$HOME/.julia/bin:$PATH"
fi

# ------------------
# -- Go
# ------------------
# Add go/bin to path
test -d "$HOME/go/bin" && export PATH="$PATH:$HOME/go/bin"

# ------------------
# -- RUST
# ------------------
# Add cargo/bin to path
test -d "$HOME/.cargo/bin" && export PATH="$PATH:$HOME/.cargo/bin"


function wetta() {
    echo "-- Fetching: wttr.in/$1"

    # Get the weather for the current location
    curl "wttr.in/$1"
}

function cheat() {
    curl "https://cheat.sh/$1"
}

# ------------------
# -- Docker
# ------------------

#alias docker=podman
alias docktop="docker attach ctop > /dev/null || docker run --rm -ti --name=ctop --volume /var/run/docker.sock:/var/run/docker.sock:ro quay.io/vektorlab/ctop:latest"

# ------------------
# -- OpenTofu
# ------------------

alias tf=tofu
alias tg=terragrunt
alias tp=tofu-press
alias tgps=tg plan -no-color | grep -E '^[[:punct:]]|Plan'

# Point terragrunt at opentofu instead of a (possibly absent) terraform binary
command -v tofu &> /dev/null && export TERRAGRUNT_TFPATH="$(command -v tofu)"

# ------------------
# -- Nix
# ------------------

# Nix
if [ -e '/nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh' ]; then
  . '/nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh'
fi
# End Nix


# ------------------
# -- LANGUAGE
# ------------------

# This fixes wrong locale settings on macOS
# export LANG=en_US.UTF-8
# export LC_ALL=en_US.UTF-8
# export LC_CTYPE=en_US.UTF-8
# export MM_CHARSET=utf8
# export LC_COLLATE="en_US.UTF-8"
# export LC_TIME="en_US.UTF-8"
# export LC_NUMERIC="en_US.UTF-8"
# export LC_MONETARY="en_US.UTF-8"
# export LC_MESSAGES="en_US.UTF-8"

#************************
# OS-X: ZSH Key Bindigns & Aliases
#************************

# Taken from: https://coderwall.com/p/a8uxma/zsh-iterm2-osx-shortcuts

if [[ $(uname) = "Darwin" ]]; then

    # OS X Keybindings
    bindkey "[D" backward-word
    bindkey "[C" forward-word
    bindkey "^[a" beginning-of-line
    bindkey "^[e" end-of-line

    # OS X Aliases
    alias openInCode="open -b com.microsoft.VSCode"
fi


# Generated for envman. Do not edit.
[ -s "$HOME/.config/envman/load.sh" ] && source "$HOME/.config/envman/load.sh"


#------------------------------------------------------------
# %%    PNPM
#------------------------------------------------------------

if [[ $(uname) == 'Darwin' ]]; then
    export PNPM_HOME="$HOME/Library/pnpm"
else
    export PNPM_HOME="$HOME/.local/share/pnpm"
fi
if [ -d "$PNPM_HOME" ]; then
    case ":$PATH:" in
      *":$PNPM_HOME:"*) ;;
      *) export PATH="$PNPM_HOME:$PATH" ;;
    esac
fi

# >>> juliaup initialize >>>
# !! Managed by juliaup; path generalized to $HOME so it works on any account !!
test -d "$HOME/.juliaup/bin" && path=("$HOME/.juliaup/bin" $path) && export PATH
# <<< juliaup initialize <<<

test -d "$HOME/.console-ninja/.bin" && export PATH="$HOME/.console-ninja/.bin:$PATH"

# >>> conda initialize >>>
# !! Managed by 'conda init'; only runs when miniforge is actually installed !!
_conda_bin="${HOMEBREW_PREFIX:-/opt/homebrew}/Caskroom/miniforge/base/bin/conda"
if [ -x "$_conda_bin" ]; then
    __conda_setup="$("$_conda_bin" 'shell.zsh' 'hook' 2> /dev/null)"
    if [ $? -eq 0 ]; then
        eval "$__conda_setup"
    else
        . "${_conda_bin%/bin/conda}/etc/profile.d/conda.sh" 2> /dev/null
    fi
    unset __conda_setup
fi
unset _conda_bin
# <<< conda initialize <<<

export PATH="$HOME/.local/bin:$PATH"

export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"  # This loads nvm
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"  # This loads nvm bash_completion

# GitHub Packages token for repos whose .npmrc uses ${NODE_AUTH_TOKEN} (and for
# `docker build --secret id=NODE_AUTH_TOKEN,env=NODE_AUTH_TOKEN`). Read from
# ~/.npmrc so the token itself never lands in this synced file.
if [ -z "$NODE_AUTH_TOKEN" ] && [ -f "$HOME/.npmrc" ]; then
    NODE_AUTH_TOKEN=$(sed -n 's#^//npm.pkg.github.com/:_authToken=##p' "$HOME/.npmrc" | head -n 1)
    [ -n "$NODE_AUTH_TOKEN" ] && export NODE_AUTH_TOKEN || unset NODE_AUTH_TOKEN
fi

# --------------------------------------------------------
# -- Host-specific overrides
# --------------------------------------------------------
# Anything that's true for this machine only (one-off app paths, local
# secrets, per-host aliases) belongs in .zshrc.local, not here. See
# zshrc.local.example for the pattern. Loaded last so it can override
# anything set above.
[ -f "$HOME/.zshrc.local" ] && source "$HOME/.zshrc.local"

# Added by Antigravity IDE
export PATH="/Users/benjaminkulnik/.antigravity-ide/antigravity-ide/bin:$PATH"

# >>> grok installer >>>
export PATH="$HOME/.grok/bin:$PATH"
fpath=(~/.grok/completions/zsh $fpath)
autoload -Uz compinit && compinit -C
# <<< grok installer <<<

# Added by the Hunk installer (https://hunk.dev)
export PATH='/home/claudius/.hunk/bin':"$PATH"

# added by hubspot installer
export PATH="/Users/benjaminkulnik/.hubspot/bin:$PATH"


# Envoke shell integration
[ -r "$HOME/.config/envoke/envoke.sh" ] && source "$HOME/.config/envoke/envoke.sh"
# pnpm
export PNPM_HOME='/Users/benjaminkulnik/Library/pnpm'
case ":$PATH:" in
  ":$PNPM_HOME/bin:"*) ;;
  *) export PATH="$PNPM_HOME/bin:$PATH" ;;
esac
# pnpm end

# Added by LM Studio CLI (lms)
export PATH="$PATH:/Users/benjaminkulnik/.lmstudio/bin"
# End of LM Studio CLI section



# Added by Antigravity CLI installer
export PATH="/Users/benjaminkulnik/.local/bin:$PATH"
