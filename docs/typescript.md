# TypeScript and JavaScript

Status: working.

One language server handles both languages, which is why they share a file.
Angular is covered here too, since `angularls` is TypeScript tooling.

`typescript-language-server` from Mason. Node 26.13.1 (LTS) via nvm at
`~/.local/share/nvm/v26.13.1/bin/node`, set as the nvm default. Node 24.13.0 is
still installed.

## Language server

`ts_ls`, configured in `lua/lsp.lua`. Note the name: the server was renamed
from `tsserver` to `ts_ls` upstream, so older guides referencing `tsserver`
will not match this config.

| Setting | Effect |
|---------|--------|
| `inlayHints.includeInlayParameterNameHints = 'all'` | Parameter names shown inline at call sites |
| `completions.completeFunctionCalls = true` | Completing a function inserts its parentheses and parameter placeholders |

Both settings are set twice, under `javascript` and under `typescript`. The
server reads each language's settings from its own key, so a setting under
`javascript` alone does not reach `.ts` files.

No `root_dir` or `root_markers` are set, so root detection falls back to
whatever nvim-lspconfig ships for `ts_ls`, which looks for `tsconfig.json`,
`jsconfig.json`, `package.json` and `.git`.

## On save

`.js`, `.ts`, `.jsx` and `.tsx` are formatted by the language server through
the shared handler in `lua/format.lua`, synchronously.

This uses the server's built-in formatter, not Prettier. There is no Prettier,
ESLint or `none-ls` integration in this config. If a project expects Prettier
formatting, saving here will fight it. Run Prettier from a terminal or add a
formatter integration if that becomes a real problem.

## Debugging

Adapter is `pwa-node`, from the `js-debug-adapter` Mason package, launched
through Node:

```
node ~/.local/share/nvim/mason/packages/js-debug-adapter/js-debug/src/dapDebugServer.js
```

`js-debug-adapter` is installed by Mason and listed in `lua/mason-setup.lua`.

Two configurations:

| Language | Name | Notes |
|----------|------|-------|
| JavaScript | Launch file | Runs the current file |
| TypeScript | Launch TS (built) | Runs the current file, with `outFiles` pointing at `${workspaceFolder}/dist/**/*.js` |

The TypeScript entry debugs **compiled output**. It expects your build to emit
to `dist/` with source maps. It does not compile for you and it does not run
`ts-node`. Build first, then debug.

## Angular

`angularls` is configured in `lua/lsp.lua` with root markers `angular.json`,
`project.json` and `workspace_required = true`, so it only starts inside an
Angular project. `ngserver` comes from Mason (`angular-language-server`). The
command is nvim-lspconfig's default, which passes `--tsProbeLocations` so
ngserver can find TypeScript (the project's `node_modules` first, then the copy
bundled with Mason's package). A bare `ngserver --stdio` crashes on start.

## Plugins that apply

- `nvim-ts-autotag` closes JSX and TSX tags automatically, driven by
  treesitter.
- `nvim-autopairs` with `check_ts = true`, so bracket pairing is treesitter
  aware rather than naive.
- `emmet-vim` is loaded but its use is mainly HTML. See
  [html-css.md](html-css.md).

## Treesitter

Parsers installed: `javascript`, `typescript`, `tsx`. The `tsx` parser handles
`.tsx` files, so JSX highlights correctly and `nvim-ts-autotag` works there.

## Gotchas

- Formatting is the language server's, not Prettier's.
