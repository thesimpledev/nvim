# Bend 2

Status: working: formatting, compiler errors and pattern-based highlighting. Bend 2.0.40,
installed by the official script into `~/.bend` (`~/.bend/bin` is on PATH in
`~/.config/fish/config.fish`).

Bend 2 is a different language from the older Bend (0.2.x on HVM). Programs
from that one do not carry over. `bend guide` prints the full language guide.

## Language server: formatting only

`bend2_fmt_lsp`, configured in `lua/lsp.lua`. This is the official server from
`tools/bend-fmt-lsp` in the Bend repository. It only formats. There is no
completion, hover or go-to-definition. A community server
(`don2e4/bend2-lsp`) has those, but it bundles its own copy of the compiler
that lags the release, and was passed over for that reason.

It was installed by hand, not by Mason:

```
git clone --depth 1 --branch v2.0.40 https://github.com/bendlang/bend.git ~/.local/src/bend
cd ~/.local/src/bend/tools/bend-fmt-lsp
npm ci --ignore-scripts
npm run build
npm install -g --ignore-scripts .
```

The global install is a link into `~/.local/src/bend`, so keep that folder. It
lives under the Node 26 nvm install, so the binary is only on PATH when nvm's
Node 26 is active (the default in new shells). When Bend updates, repeat the
steps above with the new tag.

`.bend` is registered as the `bend` filetype in `lua/lsp.lua`, since Neovim
does not know it.

## Errors on save

`lua/bend.lua` runs `bend <file> --check-only` when a `.bend` file is opened
and after each save, and shows the result as a diagnostic with source `bend`.
Bend stops at the first error, so there is at most one at a time. A clean check
clears it.

## Indentation

Bend uses two spaces. `lua/bend.lua` sets `expandtab` and a width of 2 for
`.bend` buffers. Without that the formatter follows the global tab settings and
rewrites the file with tabs.

## Running

```
bend file.bend            # check, then run main
bend file.bend -o app     # build a native binary (needs clang 19+)
bend PROOF.bend           # proof gate
bend update               # install the latest release
```

## Syntax highlighting

No treesitter grammar exists for Bend 2, and Python's parser is no stand-in:
it fails on most Bend lines. Highlighting comes from `syntax/bend.vim` in this
config, plain Vim pattern rules built from the syntax reference in
`bend guide`. It covers keywords, comments (with `TODO`, `LAW` and `PROOF`
picked out), strings, characters, numbers including `3n` Nats, capitalized type
and constructor names, `&0`/`&1`/`&2` quantities, function names at `def`,
`law` and call sites, the `+`/`-`/`~` parameter modifiers, `%` rewrites,
`{==}`, `?holes`, `@unsafe`, the GPU `!` and the operators.

Pattern rules do not understand structure, so they are less precise than a real
grammar, but they never break on code they do not recognize. Treesitter
motions (`]f`, `af` and so on) and treesitter folding do not work in `.bend`
files.

## Not available

No debugger, REPL or profiler exists for Bend.

## Gotchas

- Once a day `bend` asks bend-lang.com whether a newer version exists, sending
  its version, OS and CPU type. `BEND_NO_TELEMETRY=1` turns that off.
