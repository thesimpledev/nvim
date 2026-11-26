# Rust

Status: working. Rust 1.100 (pacman `rust` and `rust-src`), rust-analyzer and
codelldb from Mason.

## Language server

`rust_analyzer`, configured in `lua/lsp.lua`. Root markers: `Cargo.toml`,
`.git`.

| Setting | Effect |
|---------|--------|
| `check.command = "clippy"` | Diagnostics come from clippy, not plain `cargo check`, so lint warnings show as you save |

`rust-src` (pacman) is what lets rust-analyzer complete and jump into the
standard library. Without it, `std` items show as unresolved.

## On save

Formatted by rustfmt, through rust-analyzer and the shared handler in
`lua/format.lua`. A `rustfmt.toml` in the project is honoured.

## Building

No build helper. Use a terminal:

```
cargo new myapp
cargo build
cargo run
cargo test
cargo clippy
```

## Debugging

`lua/dap_setup.lua` uses the `codelldb` adapter from Mason. Build first
(`cargo build`), then `<F5>`:

- Launch Rust executable: prompts with the newest file in `target/debug/`
- Attach to process

## Treesitter

Parser: `rust`, installed. Highlighting, folding and function motions work.
