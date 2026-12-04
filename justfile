# Run `just` to list the recipes. Works from anywhere inside ~/.config, or anywhere with
# `just --justfile ~/.config/justfile <recipe>`.

# List the recipes
default:
  @just --list

# Bootstrap the machine (all steps, or some of them: `just setup brew git`)
setup *steps:
  ./.setup.sh {{steps}}

# Install and upgrade everything in the Brewfile
brew:
  brew bundle --file homebrew/Brewfile

# List installed packages that are missing from the Brewfile (add --force to uninstall them)
brew-cleanup *flags:
  brew bundle cleanup --file homebrew/Brewfile {{flags}}

# Set up an SSH key for GitHub (`just setup-github-ssh github_personal github.com-me` for another account)
setup-github-ssh *args:
  bin/setup-github-ssh {{args}}

# Apply the macOS preferences
macos:
  ./.macos

# Re-apply smudge.sed to the files with secrets (see .gitattributes)
smudge:
  #!/usr/bin/env bash
  set -euo pipefail
  files=$(git ls-files | git check-attr --stdin filter | sed -n 's/: filter: vault$//p')
  git diff --quiet -- $files || { echo "Uncommitted changes in the secret files; aborting" >&2; exit 1; }
  rm $files
  git checkout -- $files
  echo "Smudged:" $files
