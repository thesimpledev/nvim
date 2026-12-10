local cmp = require('cmp')
local cmp_autopairs = require('nvim-autopairs.completion.cmp')
local before_confirm

cmp.setup {
    snippet = {
        expand = function(args)
            vim.fn["vsnip#anonymous"](args.body) -- For `vsnip` users
        end,
    },

mapping = cmp.mapping.preset.insert({
['<Tab>'] = cmp.mapping(function(fallback)
    if cmp.visible() then
        local row, col = unpack(vim.api.nvim_win_get_cursor(0))
        before_confirm = {
            row = row,
            lines = vim.api.nvim_buf_line_count(0),
            tail = vim.api.nvim_get_current_line():sub(col + 1),
        }
        cmp.confirm({ select = true, behavior = cmp.ConfirmBehavior.Insert })
    elseif vim.fn['vsnip#jumpable'](1) == 1 then
        vim.fn.feedkeys(vim.api.nvim_replace_termcodes('<Plug>(vsnip-jump-next)', true, true, true), '')
    else
        local tabout = require('tabout')
        if not tabout.tabout() then
            fallback()
        end
    end
end, { 'i', 's' }),
    ['<C-n>'] = cmp.mapping.select_next_item(),
    ['<C-p>'] = cmp.mapping.select_prev_item(),
    ['<C-y>'] = cmp.mapping.confirm({ select = true }),
    ['<C-Space>'] = cmp.mapping.complete(),
}),
    sources = cmp.config.sources({
        { name = 'nvim_lsp' },
        { name = 'buffer' },
        { name = 'path' },
    })
}

-- Integrate autopairs with cmp
local autopairs_on_confirm_done = cmp_autopairs.on_confirm_done()
local callable_kinds = {
    [cmp.lsp.CompletionItemKind.Function] = true,
    [cmp.lsp.CompletionItemKind.Method] = true,
}

-- Keep a completed word apart from the word after the cursor: us|other -> username other.
-- Some servers replace the whole word under the cursor, so the tail is put back.
local function separate_following_word(before)
    local row, col = unpack(vim.api.nvim_win_get_cursor(0))
    local rest = vim.api.nvim_get_current_line():sub(col + 1)
    local same_line = row == before.row + vim.api.nvim_buf_line_count(0) - before.lines
    if same_line and before.tail:match('^[%w_]') and vim.endswith(before.tail, rest) then
        vim.api.nvim_buf_set_text(0, row - 1, col, row - 1, col + #rest, { ' ' .. before.tail })
        vim.api.nvim_win_set_cursor(0, { row, col })
    end
end

-- Wrap the word after the cursor as the call's argument: J|opts -> Join(opts).
-- Some servers (gopls) already insert "Join(|)", so an empty "()" is absorbed.
cmp.event:on('confirm_done', function(evt)
    local before = before_confirm
    before_confirm = nil
    if callable_kinds[evt.entry:get_kind()] then
        local row, col = unpack(vim.api.nvim_win_get_cursor(0))
        local line = vim.api.nvim_get_current_line()
        local start, skip = col, 0
        if line:sub(col, col + 1) == '()' then
            start, skip = col - 1, 1
        end
        local word = line:sub(col + 1 + skip):match('^[%w_%.]+')
        if word then
            vim.api.nvim_buf_set_text(0, row - 1, start, row - 1, col + skip + #word, { '(' .. word .. ')' })
            vim.api.nvim_win_set_cursor(0, { row, start + #word + 2 })
            return
        end
    elseif before then
        separate_following_word(before)
    end
    autopairs_on_confirm_done(evt)
end)
