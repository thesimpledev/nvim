
local dap = require('dap')

dap.adapters.go = {
  type = 'server',
  port = '${port}',
  executable = { command = 'dlv', args = { 'dap', '-l', '127.0.0.1:${port}' } },
}

dap.configurations.go = {
  { type = 'go', name = 'Debug file', request = 'launch', program = '${file}' },
  { type = 'go', name = 'Debug test (pkg)', request = 'launch', mode = 'test', program = '${fileDirname}' },
  { type = 'go', name = 'Debug package', request = 'launch', program = '${fileDirname}' },
 { 
    type = 'go', 
    name = 'Debug specific test', 
    request = 'launch', 
    mode = 'test', 
    program = '${fileDirname}',
    args = function()
        local test_name = vim.fn.input('Test name: ')
        return { '-test.run', test_name }
    end,
 },
	{
    type = 'go',
    name = 'Attach remote',
    request = 'attach',
    mode = 'remote',
    host = '127.0.0.1',
    port = '2345',
},
}

-- C# Configuration
-- Mason's bin entry on Windows is a .cmd wrapper, so run the real executable.
local netcoredbg = vim.fn.has('win32') == 1 and '/mason/packages/netcoredbg/netcoredbg/netcoredbg.exe'
    or '/mason/bin/netcoredbg'

dap.adapters.coreclr = {
    type = 'executable',
    command = vim.fn.stdpath('data') .. netcoredbg,
    args = { '--interpreter=vscode' },
}

dap.configurations.cs = {
    {
        name = 'Launch .NET DLL',
        type = 'coreclr',
        request = 'launch',
        program = function()
            return vim.fn.input('Path to dll: ', vim.fn.getcwd() .. '/bin/Debug/', 'file')
        end,
        cwd = '${workspaceFolder}',
    },
}

-- Unity Editor (Mono), which netcoredbg cannot debug. The adapter is
-- github.com/walcht/unity-dap, unpacked by hand into stdpath('data')/unity-dap.
dap.adapters.unity = {
    type = 'executable',
    command = vim.fn.stdpath('data') .. '/unity-dap/unity-debug-adapter.exe',
    args = { '--log-level=none' },
}

-- The Editor picks a new debugger port on every start and writes it to its log.
local function unity_editor_port()
    local log = (vim.env.LOCALAPPDATA or '') .. '/Unity/Editor/Editor.log'
    if vim.fn.filereadable(log) == 1 then
        for line in io.lines(log) do
            local port = line:match('^Using monoOptions.*address=127%.0%.0%.1:(%d+)')
            if port then
                return tonumber(port)
            end
        end
    end
    return tonumber(vim.fn.input('Unity debugger port: '))
end

table.insert(dap.configurations.cs, {
    name = 'Attach to Unity Editor',
    type = 'unity',
    request = 'attach',
    address = '127.0.0.1',
    port = unity_editor_port,
})

vim.keymap.set('n', '<F5>', dap.continue, { desc = 'Debug Continue' })
vim.keymap.set('n', '<leader>dc', dap.continue,  { desc = 'Debug Continue' })
vim.keymap.set('n', '<leader>do', dap.step_over, { desc = 'Debug Step Over' })
vim.keymap.set('n', '<leader>di', dap.step_into, { desc = 'Debug Step Into' })
vim.keymap.set('n', '<leader>du', dap.step_out,  { desc = 'Debug Step Out' })
vim.keymap.set('n', '<leader>db', dap.toggle_breakpoint, { desc = 'Toggle Breakpoint' })
vim.keymap.set('n', '<leader>dB', function() dap.set_breakpoint(vim.fn.input('Breakpoint condition: ')) end, { desc = 'Conditional Breakpoint' })
vim.keymap.set('n', '<leader>dr', dap.repl.open, { desc = 'Debug REPL' })
vim.keymap.set('n', '<leader>dl', dap.run_last,  { desc = 'Run Last' })
vim.keymap.set('n', '<leader>dt', dap.terminate, { desc = 'Terminate' })
vim.keymap.set('n', '<F9>', dap.toggle_breakpoint, { desc = 'Toggle Breakpoint' })
vim.keymap.set('n', '<F10>', dap.step_over, { desc = 'Step Over' })
vim.keymap.set('n', '<F11>', dap.step_into, { desc = 'Step Into' })
vim.keymap.set('n', '<S-F11>', dap.step_out, { desc = 'Step Out' })
vim.fn.sign_define('DapBreakpoint', { text = '●', texthl = '', linehl = '', numhl = '' })
vim.fn.sign_define('DapBreakpointCondition', { text = '◆', texthl = '', linehl = '', numhl = '' })
vim.fn.sign_define('DapStopped', { text = '▶', texthl = '', linehl = '', numhl = '' })

local dapui = require('dapui')
dapui.setup()
dap.listeners.after.event_initialized['dapui'] = function() dapui.open() end
dap.listeners.before.event_terminated['dapui'] = function() dapui.close() end
dap.listeners.before.event_exited['dapui'] = function() dapui.close() end
vim.keymap.set('n', '<leader>dU', function() dapui.toggle() end, { desc = 'DAP UI' })
vim.keymap.set('n', '<leader>dT', function()
    local test_name = vim.fn.expand('<cword>')
    if not test_name:match('^Test') then
        test_name = vim.fn.input('Test name: ', test_name)
    end
    require('dap').run({
        type = 'go',
        name = 'Debug ' .. test_name,
        request = 'launch',
        mode = 'test',
        program = '${fileDirname}',
        args = { '-test.run', '^' .. test_name .. '$' },
    })
end, { desc = 'Debug test under cursor' })
