# Dotfiles

My dotfiles. Based on [michaeljsmalley/dotfiles](https://github.com/michaeljsmalley/dotfiles).

## Setup

Requires Homebrew (or Linuxbrew). Clone to `~/dotfiles` and run:

```sh
~/dotfiles/makesymlinks.sh
```

The script is safe to re-run. It:

- writes stubs for `~/.zshrc`, `~/.zprofile`, `~/.bashrc`, `~/.bash_profile` and `~/.profile` that source the repo copies
- symlinks the remaining configs into `~` and `~/.config`
- installs zsh and missing CLI tools via Homebrew

Existing files are backed up to `~/dotfiles_old`.

Machine-specific config (installer PATH lines, local secrets) goes in `~/.zshrc` etc., below the stub.
