# Python

Status: editing works, debugging is not set up.

`python3` is at `/usr/bin/python3`. `pylsp` comes from Mason
(`python-lsp-server`, installed with its `all` extras).

## What is configured

`pylsp` in `lua/lsp.lua`:

| Plugin | Enabled | Purpose |
|--------|---------|---------|
| `pycodestyle` | yes | PEP 8 style checking |
| `pyflakes` | yes | Unused imports, undefined names |
| `pylint` | **no** | Deliberately off, it overlaps with pyflakes and is slow |
| `pylsp_mypy` | yes | Static type checking |

No `root_dir` or `root_markers`, so root detection uses nvim-lspconfig's
defaults for `pylsp`.

`.py` files format on save through the shared handler in `lua/format.lua`.

## mypy

The `all` extras cover `pycodestyle`, `pyflakes`, `autopep8` and `yapf`.
`pylsp-mypy` is a separate plugin that Mason does not install, so it was added
by hand into pylsp's own environment:

```
~/.local/share/nvim/mason/packages/python-lsp-server/venv/bin/python -m pip install pylsp-mypy
```

(`:PylspInstall pylsp-mypy` inside Neovim does the same.)

**A Mason reinstall or update of `python-lsp-server` rebuilds that environment
and drops the plugin.** Type errors stop appearing with no other sign. Run the
command above again after any pylsp update.

An alternative worth considering is `basedpyright` or `pyright`, which is
faster and does type checking without the plugin stack. That would mean
rewriting the config block, since the settings shape is completely different.

## Debugging

`mfussenegger/nvim-dap-python` is installed as a plugin in `lua/plugins.lua`.

**It is never set up.** `lua/dap_setup.lua` configures Go, JavaScript,
TypeScript, Zig, C and C++, but has no `require('dap-python').setup(...)` call
and no `dap.configurations.python`. So `<F5>` does nothing in a Python file
even though the plugin is loaded.

To fix, `dap-python` needs a setup call pointing at a Python with `debugpy`
installed, conventionally:

```lua
require('dap-python').setup('~/.virtualenvs/debugpy/bin/python')
```

## Treesitter

Parser: `python`, installed and working. So syntax highlighting, folding, and
the function motions (`]f`, `[f`, `af`, `if`) all work today, even with no
language server.

## Summary

Editing Python here gives you completion, mypy, pyflakes and pycodestyle
diagnostics, formatting on save, and treesitter highlighting and motions. No
debugging.
