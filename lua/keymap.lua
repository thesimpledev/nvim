vim.keymap.set('i', '<Space>', '<Space>', { noremap = true, silent = true })

-- Lead Key Maps
vim.keymap.set('n', '<Leader>v', ':Vex<CR>', { noremap = true, silent = true })
vim.keymap.set('n', '<Leader>e', ':Ex<CR>', { noremap = true, silent = true })
vim.keymap.set('n', '<Leader>ds', ':Telescope lsp_document_symbols<CR>', { noremap = true, silent = true })
vim.keymap.set('n', '<Leader>ws', ':Telescope lsp_workspace_symbols<CR>', { noremap = true, silent = true })
vim.keymap.set('n', '<leader>dd', vim.diagnostic.open_float, { desc = "Show diagnostic in a floating window" })
vim.keymap.set('n', '<leader>q', vim.diagnostic.setloclist, { desc = "Show diagnostics in location list" })
vim.keymap.set('n', '<Leader>p', '"+p', { noremap = true, silent = true }) --Paste from system clipboard
vim.keymap.set('n', '<Leader>y', '"+y', { noremap = true, silent = true }) -- copy to system clipboard normal mode
vim.keymap.set('v', '<Leader>y', '"+y', { noremap = true, silent = true }) -- copy to system clipboard visual mode
vim.keymap.set('n', '<Leader>Y', 'gg"+yG', { noremap = true, silent = true }) --Copy entire file to system clipboard
local function is_file_buf(buf)
    return vim.api.nvim_buf_is_valid(buf)
        and vim.bo[buf].buflisted
        and vim.bo[buf].buftype == ''
        and vim.bo[buf].filetype ~= 'netrw'
        and vim.api.nvim_buf_get_name(buf) ~= ''
        and vim.fn.isdirectory(vim.api.nvim_buf_get_name(buf)) == 0
end

vim.api.nvim_create_autocmd({ 'BufEnter', 'WinEnter' }, {
    callback = function(ev)
        if not is_file_buf(ev.buf) or ev.buf == vim.w.cur_file then return end
        vim.w.last_file, vim.w.cur_file = vim.w.cur_file, ev.buf
    end,
})

vim.keymap.set('n', '<Leader>b', function()
    local cur = vim.api.nvim_get_current_buf()
    local target = cur == vim.w.cur_file and vim.w.last_file or vim.w.cur_file
    if target and is_file_buf(target) then
        vim.api.nvim_set_current_buf(target)
    end
end, { noremap = true, silent = true, desc = "Switch to previous file" })
vim.keymap.set('n', '<Leader>f', vim.lsp.buf.definition, { noremap = true, silent = true })
vim.keymap.set('n', '<Leader>r', vim.lsp.buf.references, { noremap = true, silent = true })
vim.keymap.set('n', '<Leader>R', vim.lsp.buf.rename, { noremap = true, silent = true })

--LSP Shortcuts
vim.keymap.set('n', 'gd', vim.lsp.buf.definition, { noremap = true, silent = true })
vim.keymap.set('n', 'gr', vim.lsp.buf.references, { noremap = true, silent = true })
vim.keymap.set('n', '<F2>', vim.lsp.buf.rename, { noremap = true, silent = true })
vim.keymap.set('n', '<C-k>', vim.lsp.buf.signature_help, { noremap = true, silent = true })
-- Telescope setup
vim.keymap.set('n', '<C-p>', ':Telescope find_files<CR>', { noremap = true, silent = true })
vim.keymap.set('n', '<C-f>', ':Telescope live_grep<CR>', { noremap = true, silent = true }) -- Search text in files
vim.keymap.set('n', '<C-b>', ':Telescope buffers<CR>', { noremap = true, silent = true }) -- List open buffers
--vim.keymap.set('n', ']e', vim.diagnostic.goto_next, { desc = "Go to next diagnostic and suggest fix" })
--vim.keymap.set('n', '[e', vim.diagnostic.goto_prev, { desc = "Go to previous diagnostic and suggest fix" })
vim.keymap.set('v', 'J', ":m '>+1<CR>gv=gv", { noremap = true, silent = true }) -- Move selected block down
vim.keymap.set('v', 'K', ":m '<-2<CR>gv=gv", { noremap = true, silent = true }) -- Move selected block up

vim.keymap.set('n', '<Leader>h', '<C-w>h', { noremap = true, silent = true })
vim.keymap.set('n', '<Leader>l', '<C-w>l', { noremap = true, silent = true })
vim.keymap.set('n', '<Leader>k', '<C-w>k', { noremap = true, silent = true })
vim.keymap.set('n', '<Leader>j', '<C-w>j', { noremap = true, silent = true })
vim.keymap.set('n', '<Leader><CR>', ':nohlsearch<CR>', { noremap = true, silent = true })

vim.keymap.set('n', '<Leader>gd', ':Gdiff<CR>', { noremap = true, silent = true, desc = "Git diff" })

-- Flash navigation
vim.keymap.set({ 'n', 'x', 'o' }, '<leader>s', function() require('flash').jump() end, { desc = 'Flash' })
vim.keymap.set({ 'n', 'x', 'o' }, '<leader>S', function() require('flash').treesitter() end, { desc = 'Flash Treesitter' })
vim.keymap.set('o', 'r', function() require('flash').remote() end, { desc = 'Remote Flash' })
vim.keymap.set({ 'o', 'x' }, 'R', function() require('flash').treesitter_search() end, { desc = 'Treesitter Search' })
vim.keymap.set('c', '<c-s>', function() require('flash').toggle() end, { desc = 'Toggle Flash Search' })


local function on_filetype(filetypes, set_maps)
    vim.api.nvim_create_autocmd("FileType", {
        pattern = filetypes,
        callback = function(args)
            set_maps(args.buf)
        end,
    })
    for _, buf in ipairs(vim.api.nvim_list_bufs()) do
        if vim.api.nvim_buf_is_loaded(buf) and vim.tbl_contains(filetypes, vim.bo[buf].filetype) then
            set_maps(buf)
        end
    end
end

-- C/C++ CMake build cycle (see lua/cppbuild.lua)
on_filetype({ "c", "cpp" }, function(buf)
    vim.keymap.set('n', '<Leader>tc', ':CppConfigure<CR>', { noremap = true, silent = true, buffer = buf, desc = "C++ configure (cmake)" })
    vim.keymap.set('n', '<Leader>tb', ':CppBuild<CR>', { noremap = true, silent = true, buffer = buf, desc = "C++ build" })
    vim.keymap.set('n', '<Leader>tt', ':CppTest<CR>', { noremap = true, silent = true, buffer = buf, desc = "C++ test (ctest)" })
end)

on_filetype({ "go" }, function(buf)
    vim.keymap.set('n', '<Leader>tt', function() require('gotest').run_tests_for_file() end, { noremap = true, silent = true, buffer = buf, desc = "Go test package" })
    vim.keymap.set('n', '<Leader>tf', function() require('gotest').run_test_under_cursor() end, { noremap = true, silent = true, buffer = buf, desc = "Go test under cursor" })
end)

vim.keymap.set('n', '<Leader>w', function()
	for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
		if vim.api.nvim_win_get_config(win).relative ~= '' then
			vim.api.nvim_win_close(win, false)
		end
	end
end, { noremap = true, silent = true, desc = "Close floating windows" })

--Disabled for now I kind of like the letters
--local signs = { Error = "✘", Warn = "▲", Hint = "⚑", Info = "ℹ" }
--for type, icon in pairs(signs) do
--    local hl = "DiagnosticSign" .. type
--   vim.fn.sign_define(hl, { text = icon, texthl = hl, numhl = "" })
--end

vim.api.nvim_create_autocmd("CursorHold", {
	callback = function()
		local open_float = vim.b.lsp_floating_preview
		if open_float and vim.api.nvim_win_is_valid(open_float) then return end
		vim.diagnostic.open_float(nil, { focusable = false })
	end,
})

-- This is required to restore paste to telescope with unnamedplus enabled for the clipboard
vim.api.nvim_create_autocmd("FileType", {
    pattern = "TelescopePrompt",
    callback = function()
        vim.keymap.set('i', '<C-p>', '<C-r>"', { noremap = true, buffer = true, desc = "Paste yanked word in Telescope prompt" })
    end,
})
