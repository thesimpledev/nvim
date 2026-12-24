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
