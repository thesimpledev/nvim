# Bend 2

Status: working, with formatting and compiler errors only. Bend 2.0.40,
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

## Not available

No debugger, REPL or profiler exists for Bend. No treesitter grammar exists,
so there is no syntax highlighting.

## Gotchas

- Once a day `bend` asks bend-lang.com whether a newer version exists, sending
  its version, OS and CPU type. `BEND_NO_TELEMETRY=1` turns that off.
