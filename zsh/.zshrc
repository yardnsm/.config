# vim: set foldmethod=marker foldlevel=0:

if [ -n "${ZSH_DEBUGRC+1}" ]; then
    zmodload zsh/zprof
fi


# ---[ Prompt setup ]-------------------------------------------------------------------------------

# Enable Powerlevel10k instant prompt.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

[[ ! -f $ZDOTDIR/.p10k.zsh ]] \
  || source $ZDOTDIR/.p10k.zsh

source $ZDOTDIR/.zinit/plugins/romkatv---powerlevel10k/powerlevel10k.zsh-theme

# ---[ Base ]---------------------------------------------------------------------------------------

# Setting fpath
fpath=(
  $ZDOTDIR/completions
  $ZDOTDIR/functions
  $fpath
)

# fpath for homebrew completions
if [[ -n $IS_MACOS ]]; then
  fpath+=( "$(/opt/homebrew/bin/brew --prefix)/share/zsh/site-functions" )
fi

# Zinit setup {{{

# Configuration
declare -A ZINIT

ZINIT[BIN_DIR]=$ZDOTDIR/.zinit/bin
ZINIT[HOME_DIR]=$ZDOTDIR/.zinit

# Sourcing
source ${ZINIT[BIN_DIR]}/zinit.zsh

# Pluginz
# Refer to https://github.com/zdharma-continuum/zinit/wiki/Recipes-for-popular-programs
zinit ice depth=1; zinit light jeffreytse/zsh-vi-mode
zinit light zsh-users/zsh-completions
zinit light jscutlery/nx-completion
zinit ice as="program" pick="fzf-git.sh" cloneonly; zinit light junegunn/fzf-git.sh
zinit ice as="program" pick="bin/git-dsf"; zinit light zdharma-continuum/zsh-diff-so-fancy

# Only clone, do not source
# Sourcing of the prompt happens on top
zinit ice depth=1 pick=" "; zinit light romkatv/powerlevel10k

# Plugins to use when *not* inside an ssh session
if [[ -z $SSH_CONNECTION ]]; then
  zinit light zsh-users/zsh-syntax-highlighting
  zinit light zsh-users/zsh-autosuggestions
fi

# }}}
# Autoloading {{{

# Load colors and setup promptinit
autoload -U colors && colors
autoload -U promptinit && promptinit

# Initialize completion
export ZCOMPDUMP="$XDG_CACHE_HOME/zsh/zcompdump-$ZSH_VERSION"
# Ensure the cache dir exists, else compinit can't persist its dump and
# rebuilds the whole completion system (compaudit + ~1k compdefs) every startup.
[[ -d "$ZCOMPDUMP:h" ]] || mkdir -p "$ZCOMPDUMP:h"
autoload -Uz compinit
if [[ -n "$ZCOMPDUMP"(#qN.mh+24) ]]; then
  compinit -d "$ZCOMPDUMP"
else
  compinit -C -d "$ZCOMPDUMP"
fi

autoload -U edit-command-line

# }}}

# ---[ Program-specific setups ]--------------------------------------------------------------------

# homebrew {{{

if [[ -n $IS_MACOS ]]; then
  eval $(/opt/homebrew/bin/brew shellenv)
fi

# }}}
# pywal {{{

if [[ -d "$PYWAL_HOME" ]]; then
  (cat "$PYWAL_HOME/sequences" &)
fi

# }}}
# fzf {{{

# https://github.com/jeffreytse/zsh-vi-mode/issues/24#issuecomment-783981662
zvm_after_init() {
  bindkey -r '^G' # For fzf-git.sh
  source <(fzf --zsh)
  source $ZDOTDIR/.zinit/plugins/junegunn---fzf-git.sh/fzf-git.sh
}

# }}}
# tmux {{{

# Change window name to the current git dir
_tmux_update_window_name() {
  [[ -z $TMUX ]] && return;

  if git rev-parse 2> /dev/null; then
    tmux rename-window "$(basename `git rev-parse --show-toplevel`)"
  else
    tmux setw automatic-rename
  fi
}

add-zsh-hook chpwd _tmux_update_window_name \
  && _tmux_update_window_name &!

# }}}
# base16-shell {{{

# Apply BASE16_THEME before each prompt, taking the value from tmux env
_base16_shell_hook() {
  [[ -z $TMUX ]] && return;

  theme="$(tmux show-environment BASE16_THEME 2> /dev/null | awk -F'=' '{ print $2 }')"

  if [[ -n "$theme" ]]; then
    export BASE16_THEME="$theme"
  fi
}

add-zsh-hook precmd _base16_shell_hook
add-zsh-hook preexec _base16_shell_hook

# }}}
# zoxide {{{

eval "$(zoxide init zsh)"

# }}}

# Version managers
# Some more configz may be at ./.zshenv

# pyenv {{{

# Lazy load pyenv (eager `pyenv init -` costs ~70ms at every startup).
# Put the shims on PATH eagerly (cheap, no fork) so `python` still resolves to
# the pyenv version in a fresh shell; defer the slow init until pyenv is used.
if command -v "pyenv" &> /dev/null; then
  export PYENV_ROOT="${PYENV_ROOT:-$HOME/.local/share/pyenv}"
  [[ -d "$PYENV_ROOT/shims" ]] && path=("$PYENV_ROOT/shims" $path)

  function pyenv() {
    unset -f pyenv

    eval "$(command pyenv init -)"
    pyenv "$@"
  }
fi

# }}}
# fnm {{{

eval "$(fnm env --fnm-dir "$FNM_DIR")"

_fnm_autoload_hook() {
  if [[ -f .nvmrc && -r .nvmrc ]]; then
    echo "fnm: Found .nvmrc"
    fnm use
  fi
}

# add-zsh-hook chpwd _fnm_autoload_hook \
#   && _fnm_autoload_hook

# }}}
# rbenv {{{

# Lazy load rbenv
if command -v "rbenv" &> /dev/null; then
  function rbenv() {
    unset rbenv

    eval "$(command rbenv init -)"
    rbenv $@
  }
fi

# }}}
# phpbrew {{{

# Lazy load phpbrew
if command -v "phpbrew" &> /dev/null; then
  function phpbrew() {
    unset phpbrew

    source $PHPBREW_HOME/bashrc
    phpbrew $@
  }
fi

# }}}
# rust {{{

if [[ -e "$CARGO_HOME/env" ]]; then
  source $CARGO_HOME/env
fi

# }}}

# ---[ Misc ]---------------------------------------------------------------------------------------

# Sourcing
source $ZDOTDIR/aliases.zsh
source $ZDOTDIR/config.zsh
source $ZDOTDIR/functions.zsh
source $ZDOTDIR/syntax.zsh

[[ -e $ZDOTDIR/local.zsh ]] && source $ZDOTDIR/local.zsh

if [ -n "${ZSH_DEBUGRC+1}" ]; then
    zprof
fi

if command -v wt >/dev/null 2>&1; then eval "$(command wt config shell init zsh)"; fi

# pnpm
export PNPM_HOME="/Users/yardnsm/.local/share/pnpm"
case ":$PATH:" in
  *":$PNPM_HOME/bin:"*) ;;
  *) export PATH="$PNPM_HOME/bin:$PATH" ;;
esac
# pnpm end
