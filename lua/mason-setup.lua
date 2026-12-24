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
        'lua-language-server',
        'roslyn-language-server',

        -- Debug adapters
        'netcoredbg',
    },
})
