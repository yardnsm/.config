# .config

These are my dotfiles. A collection of zsh, git, vim and macOS configurations. I built this
repository completely from scratch, with the main focus of organization in mind.

This repository contains most of my `~/.config` directory, and (once again) the scripts to set up a
new machine with it.

## Installation

On a fresh macOS machine:

```bash
# Clone this repository (this prompts to install the Xcode Command Line Tools, if needed)
git clone https://github.com/yardnsm/.config ~/.config

# Run the setup script
~/.config/.setup.sh
```

After that, use [`just`](./justfile) for day-to-day tasks:

```bash
$ just brew           # Install and upgrade everything in the Brewfile
$ just brew-cleanup   # List installed packages that are missing from the Brewfile
$ just macos          # Apply the macOS preferences from .macos
```

## Protecting Secrets

I'm using `.gitattributes` filters to mask out sensitive data (this is taken from
[rafi/.config](https://github.com/rafi/.config)):

- On staging, [`clean.sed`](./clean.sed) replaces secrets with `{{ PLACEHOLDER }}`s.
- On checkout, `smudge.sed` puts the secrets back. **It's git-ignored, and never committed.**

`.setup.sh git` sets up the filters, and creates a `smudge.sed` template from `clean.sed` if it's
missing. Fill in its values, then check out the filtered files again to apply them.

----------------------------------------------------------------------------------------------------

## License

MIT © [Yarden Sod-Moriah](http://yardnsm.net/)
