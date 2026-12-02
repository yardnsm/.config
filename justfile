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

# Apply the macOS preferences
macos:
  ./.macos
