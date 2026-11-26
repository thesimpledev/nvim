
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

dap.adapters['pwa-node'] = {
  type = 'server',
  host = '127.0.0.1',
  port = '${port}',
  executable = {
    command = 'node',
    args = { vim.fn.stdpath('data') .. '/mason/packages/js-debug-adapter/js-debug/src/dapDebugServer.js', '${port}' },
  },
}

dap.configurations.javascript = {
  { type = 'pwa-node', request = 'launch', name = 'Launch file', program = '${file}', cwd = '${workspaceFolder}' },
}

dap.configurations.typescript = {
  { type = 'pwa-node', request = 'launch', name = 'Launch TS (built)', program = '${file}', cwd = '${workspaceFolder}', outFiles = { '${workspaceFolder}/dist/**/*.js' } },
}

-- codelldb (from Mason) debugs Rust and Zig.
dap.adapters.codelldb = {
    type = 'server',
    port = '${port}',
    executable = {
        command = vim.fn.stdpath('data') .. '/mason/bin/codelldb',
        args = { '--port', '${port}' },
    },
}

-- The most recently modified file in dir, or dir itself when it is empty or
-- missing, as the starting point for the executable prompt.
local function newest_in(dir)
    local newest, newest_time = nil, -1
    for name, kind in vim.fs.dir(dir) do
        if kind == 'file' then
            local stat = vim.uv.fs_stat(dir .. name)
            if stat and stat.mtime.sec > newest_time then
                newest, newest_time = name, stat.mtime.sec
            end
        end
    end
    return dir .. (newest or '')
end

local function pick_executable(dir)
    return function()
        return vim.fn.input('Path to executable: ', newest_in(vim.fn.getcwd() .. dir), 'file')
    end
end

local codelldb_attach = {
    name = 'Attach to process',
    type = 'codelldb',
    request = 'attach',
    pid = require('dap.utils').pick_process,
}

-- Zig Configuration
dap.configurations.zig = {
    {
        name = 'Launch Zig executable',
        type = 'codelldb',
        request = 'launch',
        program = pick_executable('/zig-out/bin/'),
        cwd = '${workspaceFolder}',
        stopOnEntry = false,
    },
    {
        name = 'Launch Zig test',
        type = 'codelldb',
        request = 'launch',
        program = function()
            -- Test binaries land under .zig-cache/o/<hash>/ (Zig 0.13 and later).
            return vim.fn.input('Path to test executable: ', vim.fn.getcwd() .. '/.zig-cache/o/', 'file')
        end,
        cwd = '${workspaceFolder}',
        stopOnEntry = false,
    },
    codelldb_attach,
}

-- Rust Configuration
dap.configurations.rust = {
    {
        name = 'Launch Rust executable',
        type = 'codelldb',
        request = 'launch',
        program = pick_executable('/target/debug/'),
        cwd = '${workspaceFolder}',
        stopOnEntry = false,
    },
    codelldb_attach,
}

-- C# Configuration
dap.adapters.coreclr = {
    type = 'executable',
    command = vim.fn.stdpath('data') .. '/mason/bin/netcoredbg',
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

-- C/C++ Configuration
-- gdb 14 and later speaks DAP itself, so there is no separate adapter binary
-- to install (no lldb-dap, no codelldb).
dap.adapters.gdb = {
    type = 'executable',
    command = 'gdb',
    args = { '--interpreter=dap', '--eval-command', 'set print pretty on' },
}

-- Debug builds only. An optimised binary has its variables folded away and its
-- line table reordered, so stepping through one is misleading rather than
-- broken. <leader>tc defaults to Debug.
local function pick_cpp_binary()
    return vim.fn.input('Path to executable: ', vim.fn.getcwd() .. '/build/', 'file')
end

dap.configurations.cpp = {
    {
        name = 'Launch',
        type = 'gdb',
        request = 'launch',
        program = pick_cpp_binary,
        cwd = '${workspaceFolder}',
        stopAtBeginningOfMainSubprogram = false,
    },
    {
        name = 'Attach to process',
        type = 'gdb',
        request = 'attach',
        processId = require('dap.utils').pick_process,
        cwd = '${workspaceFolder}',
    },
}

dap.configurations.c = dap.configurations.cpp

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
