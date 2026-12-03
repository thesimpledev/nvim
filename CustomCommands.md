# Complete Neovim Cheat Sheet
## Leader Key = `<Space>`

## File Navigation
| Key | Action |
|-----|--------|
| `<Space>e` | Open file explorer (Ex) |
| `<Space>v` | Open file explorer in vertical split (Vex) |
| `<Space>b` | Switch to alternate buffer |
| `<C-p>` | Telescope find files |
| `<C-f>` | Telescope live grep (search in files) |
| `<C-b>` | Telescope list open buffers |

## Window Navigation
| Key | Action |
|-----|--------|
| `<Space>h` | Move to left window |
| `<Space>l` | Move to right window |
| `<Space>k` | Move to window above |
| `<Space>j` | Move to window below |
| `<Space>w` | Close all floating windows |

## LSP Commands
| Key | Action |
|-----|--------|
| `gd` / `<Space>f` | Go to definition |
| `gr` / `<Space>r` | Find references |
| `<F2>` / `<Space>R` | Rename symbol |
| `<C-k>` | Show signature help |
| `<Space>ds` | Telescope document symbols |
| `<Space>ws` | Telescope workspace symbols |
| `gra` (normal/visual) | Code action: extract variable/function, inline, quick fixes |
| `grn` | Rename symbol across files |
| `grr` | Find references / usages |
| `gri` | Go to implementation |
| `grt` | Go to type definition |
| `gO` | Document symbols outline |
| `K` | Hover: docs, signature, return type |
| `<C-s>` (insert) | Signature help while typing a call |

## Diagnostics
| Key | Action |
|-----|--------|
| `<Space>dd` | Show diagnostic in floating window |
| `<Space>q` | Show diagnostics in location list |

## Clipboard
| Key | Action |
|-----|--------|
| `<Space>y` | Copy to system clipboard (normal/visual) |
| `<Space>Y` | Copy entire file to system clipboard |
| `<Space>p` | Paste from system clipboard |

## Text Manipulation
| Key | Action |
|-----|--------|
| `J` (visual) | Move selected block down |
| `K` (visual) | Move selected block up |
| `<Space><CR>` | Clear search highlighting |

## Git (Fugitive)
| Key | Action |
|-----|--------|
| `<Space>gd` | Git diff |

## Debugging (DAP)
| Key | Action |
|-----|--------|
| `<F5>` / `<Space>dc` | Continue |
| `<F9>` / `<Space>db` | Toggle breakpoint |
| `<F10>` / `<Space>do` | Step over |
| `<F11>` / `<Space>di` | Step into |
| `<S-F11>` / `<Space>du` | Step out |
| `<Space>dB` | Conditional breakpoint |
| `<Space>dr` | Open REPL |
| `<Space>dl` | Run last debug config |
| `<Space>dt` | Terminate debug session |
| `<Space>dU` | Toggle DAP UI |
| `<Space>dT` | Debug the Go test under the cursor |

## Go
| Key | Action |
|-----|--------|
| `<Space>tt` | Run the package tests |
| `<Space>tf` | Run the test under the cursor |

Tests also run automatically on every save. Keys are active only in Go buffers.

## C/C++ (CMake)
Keys are active only in C/C++ buffers.

| Key | Command | Action |
|-----|---------|--------|
| `<Space>tc` | `:CppConfigure` | Configure the build directory (cmake, Ninja, prompts for build type) |
| `<Space>tb` | `:CppBuild` | Build; compiler errors go to the quickfix list |
| `<Space>tt` | `:CppTest` | Run ctest |
| | `:CInit` | Copy the C templates (`.clang-format`, `.clang-tidy`, `.clangd`, `CMakeLists.txt`, `justfile`, `src/main.c`) into the current directory and configure |
| | `:CppInit` | Copy the C++ templates (`.clang-format`, `.clang-tidy`, `.clangd`, `CMakeLists.txt`) into the current directory and configure |

Debugging C++ uses the same DAP keys as everything else. `<F5>` prompts for the
binary under `build/` and attaches gdb.

## Completion (CMP)
| Key | Action |
|-----|--------|
| `<Tab>` | Confirm completion / snippet jump / tabout / indent |
| `<C-n>` | Select next completion item |
| `<C-p>` | Select previous completion item |
| `<C-y>` | Confirm selection |
| `<C-Space>` | Trigger completion |

## Treesitter (Motions and Text Objects)
| Key | Action |
|-----|--------|
| `]f` / `[f` | Next / previous function start |
| `]F` / `[F` | Next / previous function end |
| `]c` / `[c` | Next / previous class start |
| `af` / `if` (visual/operator) | Around / inner function |
| `ac` / `ic` (visual/operator) | Around / inner class |

## Flash (Navigation)
| Key | Action |
|-----|--------|
| `<Space>s` | Flash jump |
| `<Space>S` | Flash Treesitter (select syntax nodes) |
| `r` (operator) | Remote flash (after d/c/y) |
| `R` (operator/visual) | Treesitter search |
| `<C-s>` (in search) | Toggle flash during / or ? search |

## Mini.Surround
| Key | Action |
|-----|--------|
| `sa{motion}{char}` | Add surrounding (e.g., `saiw"` = surround word with ") |
| `sd{char}` | Delete surrounding (e.g., `sd"` = delete surrounding ") |
| `sr{old}{new}` | Replace surrounding (e.g., `sr"'` = change " to ') |
| `sf{char}` | Find surrounding (right) |
| `sF{char}` | Find surrounding (left) |
| `sh{char}` | Highlight surrounding |

## Comment.nvim
| Key | Action |
|-----|--------|
| `gcc` | Toggle line comment |
| `gbc` | Toggle block comment |
| `gc{motion}` | Comment with motion (e.g., `gcip` = comment paragraph) |
| `gb{motion}` | Block comment with motion |
| `gc` (visual) | Toggle line comment on selection |
| `gb` (visual) | Toggle block comment on selection |
| `gco` | Add comment below, enter insert mode |
| `gcO` | Add comment above, enter insert mode |
| `gcA` | Add comment at end of line |

## Automatic (No Keys)
| Plugin | Function |
|--------|----------|
| fidget.nvim | Shows LSP progress in bottom-right corner |
| colorizer | Inline color previews for hex/rgb values (CSS only) |
| autopairs | Auto-closes brackets, quotes, etc. |
| autotag | Auto-closes HTML/XML tags |
