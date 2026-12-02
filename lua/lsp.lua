local capabilities = require('cmp_nvim_lsp').default_capabilities()
local gotest = require('gotest')

-- Go Configuration
vim.lsp.config('gopls', {
    capabilities = capabilities,
    root_markers = {"go.mod", ".git"},
    settings = {
        gopls = {
            gofumpt = true,
            staticcheck = true,
            analyses = { unusedparams = true },
            experimentalPostfixCompletions = true,
            buildFlags = { gotest.tags_flag() },
            hoverKind = "NoDocumentation",
        },
    },
})

vim.lsp.enable('gopls')

-- C# Configuration (Roslyn, the server VS Code's C# extension uses)
vim.lsp.config('roslyn_ls', {
    capabilities = capabilities,
    settings = {
        ['csharp|background_analysis'] = {
            dotnet_analyzer_diagnostics_scope = 'openFiles',
            dotnet_compiler_diagnostics_scope = 'openFiles',
        },
        ['csharp|completion'] = {
            dotnet_show_completion_items_from_unimported_namespaces = true,
        },
    },
})

vim.lsp.enable('roslyn_ls')

-- Elixir Configuration
vim.lsp.config('elixirls', {
    capabilities = capabilities,
    cmd = { "elixir-ls" },
    root_markers = {"mix.exs", ".git"},
    settings = {
        elixirLS = {
            dialyzerEnabled = true,
            fetchDeps = false,
            enableTestLenses = true,
            suggestSpecs = true,
        },
    },
})

vim.lsp.enable('elixirls')

-- JavaScript/TypeScript Configuration
vim.lsp.config('ts_ls', {
    capabilities = capabilities,
    settings = {
        javascript = {
            inlayHints = { includeInlayParameterNameHints = 'all' },
            completions = { completeFunctionCalls = true },
        },
        typescript = {
            inlayHints = { includeInlayParameterNameHints = 'all' },
            completions = { completeFunctionCalls = true },
        },
    },
})

vim.lsp.enable('ts_ls')

-- Python Configuration
vim.lsp.config('pylsp', {
    capabilities = capabilities,
    settings = {
        pylsp = {
            plugins = {
                pycodestyle = { enabled = true },
                pyflakes = { enabled = true },
                pylint = { enabled = false },
                pylsp_mypy = { enabled = true },
            },
        },
    },
})

vim.lsp.enable('pylsp')

-- CSS Configuration
vim.lsp.config('cssls', {
    capabilities = capabilities
})

vim.lsp.enable('cssls')

-- HTML Configuration
vim.lsp.config('html', {
    capabilities = capabilities
})

vim.lsp.enable('html')

-- Angular Configuration
vim.lsp.config('angularls', {
    capabilities = capabilities,
    root_markers = {"angular.json", "project.json"},
    workspace_required = true,
})

vim.lsp.enable('angularls')

-- C/C++ Configuration
vim.lsp.config('clangd', {
    capabilities = capabilities,
    cmd = {
        "clangd",
        "--background-index",
        "--clang-tidy",
        "--header-insertion=iwyu",
        "--completion-style=detailed",
        -- clangd 22 rejects this as a bare flag: it needs the value, and
        -- without it clangd exits 1 and no C++ LSP starts at all.
        "--function-arg-placeholders=1",
    },
    init_options = {
        clangdFileStatus = true,
    },
    root_markers = { ".clangd", "compile_commands.json", "CMakeLists.txt", ".git" },
})

vim.lsp.enable('clangd')

-- Zig Configuration
vim.lsp.config('zls', {
    capabilities = capabilities,
    root_markers = {"build.zig", "build.zig.zon", ".git"},
    settings = {
        zls = {
            enable_autofix = true,
            enable_snippets = true,
            enable_inlay_hints = true,
            warn_style = true,
            highlight_global_var_declarations = true,
            enable_build_on_save = true,
            enable_semantic_tokens = true,
        },
    },
})

vim.lsp.enable('zls')

-- Rust Configuration
vim.lsp.config('rust_analyzer', {
    capabilities = capabilities,
    root_markers = {"Cargo.toml", ".git"},
    settings = {
        ['rust-analyzer'] = {
            check = { command = "clippy" },
        },
    },
})

vim.lsp.enable('rust_analyzer')

-- OCaml Configuration
vim.lsp.config('ocamllsp', {
    capabilities = capabilities,
    root_markers = {"dune-project", "dune-workspace", ".opam", ".git"},
    settings = {
        codelens = { enable = true },
    },
})

vim.lsp.enable('ocamllsp')

-- GDScript Configuration (Godot 4)
-- lspconfig's default cmd connects straight to the Godot editor on
-- 127.0.0.1:6005, so no ncat is needed.
vim.lsp.config('gdscript', {
    capabilities = capabilities,
    root_markers = {"project.godot", ".git"},
})

vim.lsp.enable('gdscript')

-- Bend 2 Configuration
-- The official server only formats. Errors come from lua/bend.lua, which runs
-- the real bend compiler on save.
vim.filetype.add({ extension = { bend = 'bend' } })

vim.lsp.config('bend2_fmt_lsp', {
    capabilities = capabilities,
    cmd = { "bend2-fmt-lsp", "--stdio" },
    filetypes = { "bend" },
    root_markers = { ".git" },
})

vim.lsp.enable('bend2_fmt_lsp')

-- Lua Configuration (LÖVE / Love2D + Neovim)
local function start_lua_ls()
    vim.lsp.start({
        name = "lua_ls",
        cmd = { vim.fn.exepath("lua-language-server") },
        root_dir = vim.fs.root(0, {".luarc.json", ".luarc.jsonc", ".git"}) or vim.fn.getcwd(),
        capabilities = capabilities,
        settings = {
            Lua = {
                runtime = {
                    version = "LuaJIT",
                },
                diagnostics = {
                    globals = { "love", "vim" },
                },
                workspace = {
                    checkThirdParty = true,
                    library = {
                        vim.env.VIMRUNTIME,
                    },
                },
                telemetry = {
                    enable = false,
                },
            },
        },
    })
end

vim.api.nvim_create_autocmd("FileType", {
    pattern = "lua",
    callback = start_lua_ls,
})

-- Start for any lua buffers already open at init time
if vim.bo.filetype == "lua" then
    start_lua_ls()
end

-- Diagnostic Configuration
vim.diagnostic.config({
    virtual_text = {
        prefix = "●",
        source = "always",
    },
    signs = true,
    float = {
        border = "rounded",
        source = "always",
    },
    underline = true,
    update_in_insert = false,
    severity_sort = true,
})

-- Auto-run Go tests on save
vim.api.nvim_create_autocmd("BufWritePost", {
    pattern = "*.go",
    callback = function()
        gotest.run_tests_for_file()
    end,
})
