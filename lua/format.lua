-- Format on save for every language whose attached server can format.
-- Buffers with no formatting server are saved as they are, with no error.
local M = {}

function M.should_format(clients)
    for _, client in ipairs(clients) do
        if client:supports_method('textDocument/formatting') then
            return true
        end
    end
    return false
end

-- Synchronous, so the sorted imports with unused ones removed are in the
-- buffer before it is written. vim.lsp.buf.code_action is asynchronous and
-- lands after the write.
local function organize_go_imports(buf)
    local client = vim.lsp.get_clients({ bufnr = buf, name = 'gopls' })[1]
    if not client then
        return
    end
    local params = vim.lsp.util.make_range_params(0, client.offset_encoding)
    params.context = { only = { "source.organizeImports" }, diagnostics = {} }
    local result = client:request_sync('textDocument/codeAction', params, 3000, buf)
    for _, action in ipairs((result and result.result) or {}) do
        if action.edit then
            vim.lsp.util.apply_workspace_edit(action.edit, client.offset_encoding)
        end
    end
end

vim.api.nvim_create_autocmd("BufWritePre", {
    group = vim.api.nvim_create_augroup('format_on_save', { clear = true }),
    callback = function(args)
        if not M.should_format(vim.lsp.get_clients({ bufnr = args.buf })) then
            return
        end
        if vim.bo[args.buf].filetype == "go" then
            organize_go_imports(args.buf)
        end
        vim.lsp.buf.format({ bufnr = args.buf, async = false })
    end,
})

return M
