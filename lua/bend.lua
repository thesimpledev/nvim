-- Bend errors on save. The official Bend language server only formats, so
-- after each save this runs `bend <file> --check-only` and shows the error it
-- reports (bend stops at the first one) as a diagnostic.
local M = {}

local namespace = vim.api.nvim_create_namespace('bend')

-- bend marks the failing source line as "N>|" and puts a caret under the
-- column on the following "  |" line.
local function location(lines, start)
    for i = start, #lines do
        local lnum = lines[i]:match('^%s*(%d+)>|')
        if lnum then
            local caret_line = lines[i + 1] or ''
            local bar = caret_line:find('|', 1, true)
            local caret = caret_line:find('^', 1, true)
            local col = (bar and caret) and (caret - bar - 1) or 0
            return tonumber(lnum) - 1, math.max(col, 0), i + 1
        end
    end
end

function M.parse(output)
    local lines = vim.split(output, '\n', { trimempty = true })
    local message = {}
    local in_error = false
    local location_start
    for i, line in ipairs(lines) do
        if line == 'Error:' then
            in_error = true
        elseif line == 'Location:' then
            location_start = i + 1
            break
        elseif in_error then
            table.insert(message, (line:gsub('^%- ', '')))
        end
    end
    if not in_error then
        return {}
    end

    local lnum, col, caret_index = 0, 0, nil
    if location_start then
        local found_lnum, found_col, found_caret = location(lines, location_start)
        if found_lnum then
            lnum, col, caret_index = found_lnum, found_col, found_caret
        end
    end
    if caret_index then
        for i = caret_index + 1, #lines do
            if not lines[i]:match('^%s*%d*%s*>?|') then
                table.insert(message, lines[i])
            end
        end
    end

    return { { lnum = lnum, col = col, message = table.concat(message, '\n') } }
end

local function check(buf)
    local file = vim.api.nvim_buf_get_name(buf)
    if vim.fn.executable('bend') == 0 then
        return
    end
    vim.system({ 'bend', file, '--check-only' }, { text = true }, function(result)
        local output = (result.stdout or '') .. (result.stderr or '')
        local diagnostics = vim.tbl_map(function(d)
            return {
                lnum = d.lnum,
                col = d.col,
                message = d.message,
                severity = vim.diagnostic.severity.ERROR,
                source = 'bend',
            }
        end, M.parse(output))
        vim.schedule(function()
            if vim.api.nvim_buf_is_valid(buf) then
                vim.diagnostic.set(namespace, buf, diagnostics)
            end
        end)
    end)
end

-- Bend is indented with two spaces. The formatter follows these options, so
-- without them it rewrites the file with tabs.
vim.api.nvim_create_autocmd('FileType', {
    group = vim.api.nvim_create_augroup('bend_indent', { clear = true }),
    pattern = 'bend',
    callback = function(args)
        vim.bo[args.buf].expandtab = true
        vim.bo[args.buf].shiftwidth = 2
        vim.bo[args.buf].tabstop = 2
        vim.bo[args.buf].softtabstop = 2
    end,
})

vim.api.nvim_create_autocmd({ 'BufWritePost', 'BufReadPost' }, {
    group = vim.api.nvim_create_augroup('bend_check', { clear = true }),
    pattern = '*.bend',
    callback = function(args)
        check(args.buf)
    end,
})

return M
