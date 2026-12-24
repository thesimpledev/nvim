# C#

Status: working. .NET SDK 10 (winget `Microsoft.DotNet.SDK.10`), Roslyn language server
(Mason `roslyn-language-server`), netcoredbg for debugging (Mason).

## Language server

`roslyn_ls`, configured in `lua/lsp.lua`. This is Microsoft's Roslyn server,
the same one the official C# VS Code extension runs. It replaced OmniSharp,
which is in maintenance mode.

Root detection is nvim-lspconfig's default for `roslyn_ls`: it looks for a
`.sln`, then a `.csproj`, from the file upward. Open a file inside the project
and the server loads the whole solution; the first load takes a few seconds and
prints "Roslyn project initialization complete".

| Setting | Effect |
|---------|--------|
| `csharp\|background_analysis` scopes = `openFiles` | Analyzer and compiler diagnostics for open files only, which keeps large solutions fast |
| `csharp\|completion.dotnet_show_completion_items_from_unimported_namespaces` | Completes types not yet imported and adds the `using` |

## On save

`.cs` files are formatted by Roslyn through the shared handler in
`lua/format.lua`. Roslyn honours `.editorconfig`.

## Building

No build helper. Use a terminal:

```
dotnet new console -o MyApp
dotnet build
dotnet run
dotnet test
```

## Debugging

`lua/dap_setup.lua` defines a `coreclr` adapter running Mason's `netcoredbg`.
On Windows it runs `netcoredbg.exe` directly, because the entry in `mason\bin`
is a `.cmd` wrapper.
Build first (`dotnet build`), then `<F5>` and pick "Launch .NET DLL", which
prompts with `bin/Debug/`. The DLL is at
`bin/Debug/net10.0/<ProjectName>.dll`.

## Treesitter

Parser: `c_sharp`, installed. Highlighting, folding and function and class
motions work.

## Gotchas

- Roslyn needs the .NET SDK on PATH (`dotnet`). Install it with
  winget.
- A folder with no `.sln` or `.csproj` gets no project context, so most
  diagnostics will be missing. Create the project first.
