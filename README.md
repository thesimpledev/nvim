# Neovim Setup

## Neovim version and install

Current version: **Neovim 0.12.6** (as of 2026-11-26).

Neovim is installed from the official release tarball on GitHub, not from
pacman or the AUR. It lives in `/usr/local/nvim`, with `/usr/local/bin/nvim`
linked to `/usr/local/nvim/bin/nvim`. The `vi` and `vim` aliases in
`~/.config/fish/config.fish`, plus `EDITOR`, `VISUAL` and git's editor, all
run `nvim` through that link, so they follow every upgrade.

To upgrade:

```
gh release download v<VERSION> --repo neovim/neovim --pattern nvim-linux-x86_64.tar.gz --dir ~/Downloads/nvim-<VERSION>
sha256sum ~/Downloads/nvim-<VERSION>/nvim-linux-x86_64.tar.gz
gh release view v<VERSION> --repo neovim/neovim --json assets --jq '.assets[] | select(.name=="nvim-linux-x86_64.tar.gz") | .digest'
pkexec mv /usr/local/nvim /usr/local/nvim.<OLD_VERSION>
pkexec mkdir -m 0755 /usr/local/nvim
pkexec tar -xzf ~/Downloads/nvim-<VERSION>/nvim-linux-x86_64.tar.gz -C /usr/local/nvim --strip-components=1 --no-same-owner
nvim --version
```

The two checksums must match before extracting. The old tree is kept as
`/usr/local/nvim.<OLD_VERSION>` as a fallback; delete it once the new version
is working.

## First run

Open Neovim and run:

:PlugInstall

Restart Neovim. Mason will automatically install all configured language servers on first launch based on your mason-setup.lua.

## Language notes

[docs/](docs/) has one file per language covering how it is set up here: which
language server runs, what happens on save, how to build, test and debug, and
what is currently broken or missing on this machine.

## Userful health commands
:LspInfo
:checkhealth lsp
:checkhealth mason

