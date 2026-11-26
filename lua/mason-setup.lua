require('mason').setup()

-- Servers are enabled explicitly in lsp.lua, so mason-lspconfig only maps
-- names and never starts anything on its own.
require('mason-lspconfig').setup({
    automatic_enable = false,
})

require('mason-tool-installer').setup({
    ensure_installed = {
        -- Language servers
        'gopls',
        'typescript-language-server',
        'css-lsp',
        'html-lsp',
        'angular-language-server',
        'zls',
        'elixir-ls',
        'lua-language-server',
        'rust-analyzer',
        'roslyn-language-server',
        'ocaml-lsp',
        'python-lsp-server',

        -- Formatters
        'ocamlformat',

        -- Debug adapters
        'codelldb',
        'netcoredbg',
        'js-debug-adapter',
    },
})
