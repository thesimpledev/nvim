# Neovim Setup (Windows 11)

This branch, `windows11`, is the Windows version of the config. It supports C#
(including Unity) and Go, plus Lua for editing the config itself. The Linux
version with more languages is on `master`.

## Neovim version and install

Current version: **Neovim 0.12.7** (as of 2026-12-24). 0.12.6 or newer is
required.

Run these in PowerShell, then open a new terminal so the PATH changes apply:

```powershell
winget install --id Neovim.Neovim --exact --version 0.12.7
winget install --id BurntSushi.ripgrep.MSVC --exact
winget install --id tree-sitter.tree-sitter-cli --exact
winget install --id Microsoft.DotNet.SDK.10 --exact
winget install --id GoLang.Go --exact
go install github.com/go-delve/delve/cmd/dlv@latest
```

nvim-treesitter also needs a C compiler. This config uses `gcc` on Windows
(TDM-GCC works) unless the `CC` environment variable names another one.

The C# language server needs the .NET 10 runtime or later, which the SDK
includes.

## Config and plugin manager

Back up any existing `%LOCALAPPDATA%\nvim` first.

```powershell
git clone -c core.autocrlf=false -b windows11 https://github.com/thesimpledev/nvim "$env:LOCALAPPDATA\nvim"
iwr -useb https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim | ni "$env:LOCALAPPDATA\nvim-data\site\autoload\plug.vim" -Force
```

## vi, vim and the default editor

`vi` and `vim` are two small files, `vi.cmd` and `vim.cmd`, in a folder on the
PATH (`~\.local\bin` here), each containing:

```
@"%ProgramFiles%\Neovim\bin\nvim.exe" %*
```

`EDITOR`, `VISUAL` and Git's editor:

```powershell
[Environment]::SetEnvironmentVariable('EDITOR', 'nvim', 'User')
[Environment]::SetEnvironmentVariable('VISUAL', 'nvim', 'User')
git config --global core.editor nvim
```

## First run

On the first start, errors about missing modules are expected because the
plugins are not installed yet. Run:

:PlugInstall

Restart Neovim. Mason then installs the language servers and debugger listed in
`lua/mason-setup.lua`, and nvim-treesitter builds the parsers listed in
`lua/additional.lua`.

## Upgrading

```powershell
winget upgrade --id Neovim.Neovim --exact
nvim --version
```

## Where things live

| What | Path |
|------|------|
| Config | `%LOCALAPPDATA%\nvim` |
| Plugins | `%LOCALAPPDATA%\nvim-data\plugged` |
| Mason tools | `%LOCALAPPDATA%\nvim-data\mason` |
| Parsers | `%LOCALAPPDATA%\nvim-data\site\parser` |

## Language notes

[docs/](docs/) has one file per language covering how it is set up here: which
language server runs, what happens on save, how to build, test and debug, and
what is currently broken or missing on this machine.

## Useful health commands
:LspInfo
:checkhealth lsp
:checkhealth mason
