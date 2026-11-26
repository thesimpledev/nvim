# OCaml

Status: working. OCaml 5.5.2 and dune 3.23 in the opam `default` switch,
ocaml-lsp and ocamlformat from Mason.

## Toolchain

opam is a pacman package. The compiler lives in an opam switch:

```
opam init --no-setup --bare
opam switch create default ocaml-base-compiler.5.5.2
```

`~/.config/fish/config.fish` runs `opam env --shell=fish | source`, which puts
the switch on PATH in new shells.

pacman also installed its own OCaml 5.5.0 as a dependency of opam. The opam
switch comes first on PATH, so it is the one in use.

## Language server

`ocamllsp`, configured in `lua/lsp.lua`. Root markers: `dune-project`,
`dune-workspace`, `.opam`, `.git`. Code lenses are on, so inferred types show
above top-level definitions.

ocamllsp gets project information from dune, which needs a `dune` file next to
the sources (and a `dune-project` at the root). Without one it still
type-checks single files, but reports "No config found for file ... Try
calling 'dune build'" and cannot see other modules. Neovim must be started from
a shell that has the opam environment (any new fish shell does), so ocamllsp
can run `dune`.

## On save

Formatted by ocamlformat through ocamllsp and the shared handler in
`lua/format.lua`. **ocamlformat only runs when the project has a
`.ocamlformat` file**, so a project without one is saved as it is. The smallest
one is a single line:

```
profile = default
```

## Debugging

Nothing configured.

## Treesitter

Parsers: `ocaml` and `ocaml_interface` (`.mli`), installed.
