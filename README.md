# Dotfiles

A backup of my dotfiles. Based on [michaeljsmalley/dotfiles](https://github.com/michaeljsmalley/dotfiles).

![Preview](img/screenshot.png)

## Usage

Homebrew (or Linuxbrew on Linux) must already be installed. Clone the repository to `~/dotfiles` then run the `makesymlinks.sh` script. This will then:

1. Backup any existing files in `~` with the same name to `~/dotfiles_old`
2. Write small stubs for the shell startup files (`~/.zshrc`, `~/.zprofile`, `~/.bashrc`, `~/.bash_profile`, `~/.profile`) that source the copies in `~/dotfiles`. They are real files rather than symlinks, so installers that rewrite or append to them no longer break the link: their additions land below the stub and stay machine-local.
3. Symlink the remaining files from `~/dotfiles` to `~` (and `~/.config`)
4. Install `zsh` (via `apt`/`yum` on Linux, or point you at `brew install zsh` on macOS) and set it up with `oh-my-zsh`
5. Install any of the CLI tools below that are missing, via Homebrew

The script is safe to re-run: existing stubs (and anything below them), correct symlinks, an already-installed shell, and already-installed packages are all left untouched.

## List of installed services

- [oh-my-zsh](http://github.com/robbyrussell/oh-my-zsh.git)
- [ZSH Autosuggestions](https://github.com/zsh-users/zsh-autosuggestions)
- [Powerlevel10k](https://github.com/romkatv/powerlevel10k.git)
- [Tmux plug-in manager](https://github.com/tmux-plugins/tpm)
- [Tmux](https://github.com/gpakosz/.tmux)

## CLI dependencies (installed via Homebrew)

`starship`, `direnv`, `zoxide`, `mcfly`, `eza`, `bat`, `bun`, `ripgrep`, `gh`, `herdr`

## Credit

Credit for the `makesymlinks` script goes to [michaeljsmalley](https://github.com/michaeljsmalley/dotfiles).

## Information & Help

Information about the ZSH on the [ubuntuusers.de (german)](https://wiki.ubuntuusers.de/Zsh/)
