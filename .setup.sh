#!/usr/bin/env bash

# Bootstrap a (macOS) machine from this repository. Every step is safe to re-run.
#
#   ~/.config/.setup.sh               # Run all steps
#   ~/.config/.setup.sh brew git      # Run only some of them
#
# Steps: xcode, homebrew, brew, symlinks, git, runtimes, tmux
#
# macOS preferences are not applied here; run `just macos` for that.
# --------------------------------------------------------------------------------------------------

set -o pipefail

CONFIG_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

readonly CONFIG_ROOT
readonly BREWFILE="$CONFIG_ROOT/homebrew/Brewfile"
readonly STEPS=(xcode homebrew brew symlinks git runtimes tmux)

# Files to link into $HOME, as "<path in this repo> <path relative to $HOME>". Most tools read
# ~/.config on their own, so only list here what can't be found otherwise.
readonly SYMLINKS=(
  # zsh reads ~/.zshenv before it knows about $ZDOTDIR
  "zsh/.zshenv .zshenv"
  "claude/skills .claude/skills"
)

# Output {{{

output::info() {
  printf "\\n\\e[36m     %b\\e[0m\\n\\n" "$1"
}

output::success() {
  printf "\\e[0;32m     ●\\e[0m  %b\\n" "$1"
}

output::error() {
  printf "\\e[0;31m     ✘\\e[0m  %b\\n" "$1"
}

output::status() {
  printf "\\e[0;33m     ℹ\\e[0m  %b\\n" "$1"
}

output::result() {
  if [[ "$1" -eq 0 ]]; then
    output::success "$2"
  else
    output::error "$2 \\e[0;35m(exited with $1)\\e[0m"
  fi

  return "$1"
}

# }}}
# Commands {{{

commands::exists() {
  command -v "$1" &> /dev/null
}

# Run a command quietly, print the result, and show its stderr if it failed
commands::execute() {
  local -r cmd="$1"
  local -r msg="${2:-$1}"
  local -r log="$(mktemp)"
  local exit_code=0

  eval "$cmd" > /dev/null 2> "$log" \
    || exit_code=$?

  output::result "$exit_code" "$msg"

  if [[ "$exit_code" -ne 0 ]]; then
    sed 's/^/          ↳ /' "$log"
  fi

  rm -f "$log"
  return "$exit_code"
}

# }}}
# Sudo {{{

# Ask for the password once, then keep the sudo timestamp fresh until the script exits, so steps
# that need sudo halfway through (the Homebrew installer, casks) don't stop to ask again or fail
sudo::keep_alive() {
  output::info "Sudo"

  sudo -v
  output::result $? "Permission to destroy this machine was granted" \
    || return 1

  while true; do
    sudo -n true
    sleep 60
    kill -0 "$$" || exit
  done &> /dev/null &
  SUDO_KEEP_ALIVE_PID=$!

  # Stop the loop when the script exits (it would notice by itself, but only after a minute)
  trap 'kill "$SUDO_KEEP_ALIVE_PID" &> /dev/null' EXIT
}

# }}}

# Step: xcode {{{

step::xcode() {
  output::info "Xcode Command Line Tools"

  if xcode-select --print-path &> /dev/null; then
    output::success "Xcode Command Line Tools are installed"
    return 0
  fi

  xcode-select --install &> /dev/null
  output::status "Follow the installer that just opened, then run this script again."
  exit 1
}

# }}}
# Step: homebrew {{{

load_homebrew() {
  local brew_bin

  for brew_bin in /opt/homebrew/bin/brew /usr/local/bin/brew; do
    if [[ -x "$brew_bin" ]]; then
      eval "$("$brew_bin" shellenv)"
      return 0
    fi
  done

  return 1
}

step::homebrew() {
  output::info "Homebrew"

  if commands::exists brew; then
    output::success "Homebrew is installed"
    return 0
  fi

  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  load_homebrew

  output::result $? "Homebrew"
}

# }}}
# Step: brew {{{

step::brew() {
  output::info "Homebrew packages"

  # Not quiet: this one takes a while, so show the progress
  brew bundle --file "$BREWFILE"
  output::result $? "brew bundle"
}

# }}}
# Step: symlinks {{{

# shellcheck disable=SC2088 # "~/..." is display text
step::symlinks() {
  output::info "Symlinks"

  local item src dest

  for item in "${SYMLINKS[@]}"; do
    src="$CONFIG_ROOT/${item%% *}"
    dest="$HOME/${item#* }"

    if [[ -L "$dest" ]] && [[ "$(readlink "$dest")" == "$src" ]]; then
      output::success "~/${item#* } (already linked)"
    elif [[ -e "$dest" ]] || [[ -L "$dest" ]]; then
      output::error "~/${item#* } already exists; skipping"
    else
      mkdir -p "$(dirname "$dest")"
      commands::execute "ln -s '$src' '$dest'" "~/${item#* } -> ~${src#"$HOME"}"
    fi
  done
}

# }}}
# Step: git {{{

# Secrets are kept out of git by the `vault` filter (see .gitattributes): `clean.sed` swaps them for
# placeholders when staging, and `smudge.sed` (git-ignored) puts them back on checkout.
#
# If `smudge.sed` is missing, a template is created from `clean.sed`, to be filled in by hand.
setup_secrets() {
  if [[ -f smudge.sed ]]; then
    output::success "smudge.sed exists"
  else
    sed 's/^.*\({{.*}}\).*$/s\/\1\/value\//' clean.sed > smudge.sed
    output::result $? "Created a smudge.sed template; fill in its values"
  fi

  commands::execute "git config --local filter.vault.clean 'sed -f $CONFIG_ROOT/clean.sed'" \
    "Set the 'clean' filter"

  commands::execute "git config --local filter.vault.smudge 'sed -f $CONFIG_ROOT/smudge.sed'" \
    "Set the 'smudge' filter"
}

step::git() {
  output::info "Git"

  commands::execute "git submodule update --init --recursive" \
    "Submodules (tpm, zinit)"

  setup_secrets

  if commands::exists pre-commit; then
    commands::execute "pre-commit install" \
      "Install pre-commit hooks (gitleaks)"
  else
    output::error "pre-commit is not installed; skipping the git hooks"
  fi
}

# }}}
# Step: runtimes {{{

step::runtimes() {
  output::info "Language runtimes"

  if ! commands::exists mise; then
    output::error "mise is not installed; skipping"
    return 1
  fi

  mise install
  output::result $? "mise install"
}

# }}}
# Step: tmux {{{

step::tmux() {
  output::info "tmux plugins"

  if [[ ! -x "$CONFIG_ROOT/tmux/tpm/bin/install_plugins" ]]; then
    output::error "tpm is missing; run the 'git' step first"
    return 1
  fi

  commands::execute "$CONFIG_ROOT/tmux/tpm/bin/install_plugins" \
    "Install tmux plugins"
}

# }}}

main() {
  local step
  local -a failed=()

  if [[ "$(uname -s)" != "Darwin" ]]; then
    output::error "This script only supports macOS"
    exit 1
  fi

  cd "$CONFIG_ROOT" \
    || exit 1

  load_homebrew

  if [[ $# -eq 0 ]]; then
    set -- "${STEPS[@]}"
  fi

  for step in "$@"; do
    if [[ " ${STEPS[*]} " != *" $step "* ]]; then
      output::error "Unknown step: $step (available: ${STEPS[*]})"
      exit 1
    fi
  done

  sudo::keep_alive \
    || exit 1

  for step in "$@"; do
    "step::$step" \
      || failed+=("$step")
  done

  printf "\\n"

  if [[ ${#failed[@]} -eq 0 ]]; then
    output::success "All done! Run 'just macos' to apply the macOS preferences."
  else
    output::error "Done, with failures in: ${failed[*]}"
    exit 1
  fi
}

main "$@"

# vim: set foldmethod=marker foldlevel=0:
