# Zig

Status: working. Zig 0.17.1 (pacman), zls 0.17.0 (Mason), debugging through
codelldb (Mason).

`zig` is a system package at `/usr/bin/zig`. `zls` comes from Mason.

## Language server

`zls`, configured in `lua/lsp.lua`. Root markers: `build.zig`,
`build.zig.zon`, `.git`.

| Setting | Value | Effect |
|---------|-------|--------|
| `enable_autofix` | true | |
| `enable_snippets` | true | |
| `enable_inlay_hints` | true | Inline parameter and type hints |
| `warn_style` | true | Style warnings as diagnostics |
| `highlight_global_var_declarations` | true | |
| `enable_build_on_save` | true | See below |
| `enable_semantic_tokens` | true | |

`enable_build_on_save` is on. On its own zls only catches syntax errors. With
this setting it runs `zig build` in the background (it uses a `check` step if
`build.zig` defines one) and shows the compiler's errors, such as type
mismatches, as diagnostics.

Only files the build actually compiles get these errors. A `.zig` file that
nothing imports from `build.zig`'s root modules still only gets syntax errors.
A folder with no `build.zig` gets syntax errors only.

## On save

`.zig` files are formatted by zls through the shared handler in
`lua/format.lua`, synchronously. That is `zig fmt` behaviour, which is not
configurable by design.

## Building

There is no build helper for Zig. No commands, no keybindings. Use a terminal:

```
zig build
zig build run
zig test src/main.zig
```

C and C++ have `lua/cppbuild.lua` and the `<Space>t*` keys. Go has automatic
tests on save. Zig has neither. If Zig becomes a main language here, that gap
is the thing to fill.

## Debugging

`lua/dap_setup.lua` uses the `codelldb` adapter from Mason, shared with Rust.
Build first (`zig build`), then `<F5>` and pick one of:

- Launch Zig executable: prompts with the newest file in `zig-out/bin/`
- Launch Zig test: prompts with `.zig-cache/o/`. `zig test` builds its binary
  under a hashed folder there; `zig test src/main.zig --test-no-exec
  -femit-bin=zig-out/test` puts it somewhere predictable instead.
- Attach to process

## Treesitter

Parser: `zig`, installed. Function motions work.

## Gotchas

- `zls` is a Mason binary. Your shell cannot see it, Neovim can.
- zls version and zig version need to match reasonably closely. zls tracks the
  Zig release cycle and a mismatch produces confusing parse errors rather than
  a clear complaint. If diagnostics look nonsensical after a `zig` upgrade,
  install the matching zls, for example `:MasonInstall --force zls@0.17.0`.
  Mason does not upgrade an installed package on its own.
