local util = require('config.util')
local command = vim.api.nvim_create_user_command

--[[ :new opens a vertical split, :hnew a horizontal one ]]
command('New', 'vnew', {})
command('Hnew', 'new', {})
-- Expand only when the word is the whole command, so `:s/new/old/` is left alone
local function abbrev(from, to)
    vim.keymap.set(
        'ca',
        from,
        function() return (vim.fn.getcmdtype() == ':' and vim.fn.getcmdline() == from) and to or from end,
        { expr = true }
    )
end
abbrev('new', 'New')
abbrev('hnew', 'Hnew')

--[[ :Run <cmd> runs a shell command in a vertical terminal split ]]
command('Run', function(opts) vim.cmd('vsplit | term ' .. opts.args) end, { nargs = '+' })

--[[ :T <cmd> runs a command in a bottom terminal split, already in terminal mode; Ctrl-C ends it and closes the split ]]
command('T', function(opts)
    vim.cmd('botright split | term ' .. opts.args)
    vim.cmd.startinsert()
    local buf = vim.api.nvim_get_current_buf()
    vim.api.nvim_create_autocmd('TermClose', {
        buffer = buf,
        callback = function() vim.schedule(function() pcall(vim.api.nvim_buf_delete, buf, { force = true }) end) end,
    })
end, { nargs = '+', complete = 'shellcmd' })

--[[ :RunCode compiles/runs the current file, from the project root ]]
local runners = {
    c = {
        default = 'gcc % -o $fileBase && $fileBase',
        debug = 'gcc -g % -o $fileBase && $fileBase',
    },
    cpp = {
        default = 'g++ % -o  $fileBase && $fileBase',
        debug = 'g++ -g % -o  $fileBase',
        competitive = 'g++ -std=c++17 -Wall -DAL -O2 % -o $fileBase && $fileBase',
    },
    go = { default = 'go run %' },
    html = { default = 'firefox $filePath' },
    js = { default = 'node $relativePath' },
    lua = { default = 'lua %' },
    py = { default = 'python3 %' },
    rs = { default = 'rustc % && $fileBase' },
    ts = { default = 'tsc % && node $fileBase' },
}

local function expand(cmd, root)
    -- Order matters: `$file` would otherwise eat the front of `$fileBase`
    local vars = {
        { '%', vim.fn.expand('%') },
        { '$fileBase', vim.fn.expand('%:r') },
        { '$filePath', vim.fn.expand('%:p') },
        { '$file', vim.fn.expand('%') },
        { '$dir', vim.fn.expand('%:p:h') },
        { '#', vim.fn.expand('#') },
        { '$altFile', vim.fn.expand('#') },
        { '$gitRoot', root },
        { '$relativePath', vim.fs.relpath(root, vim.fn.expand('%:p')) or vim.fn.expand('%') },
    }
    for _, var in ipairs(vars) do
        cmd = cmd:gsub(vim.pesc(var[1]), (var[2]:gsub('%%', '%%%%')))
    end
    print(cmd)
    return cmd
end

command('RunCode', function()
    local choices = runners[vim.fn.expand('%:e')]
    if not choices then
        vim.notify("The filetype isn't included in the list", vim.log.levels.WARN, { title = 'Code Runner' })
        return
    end
    local root = util.project_root()
    local function run(cmd) vim.cmd('bot 10 new | term cd ' .. root .. ' && ' .. expand(cmd, root)) end

    local names = vim.tbl_keys(choices)
    if #names == 1 then return run(choices[names[1]]) end
    vim.ui.select(names, { prompt = 'Choose a command: ' }, function(choice)
        if choice then run(choices[choice]) end
    end)
end, { desc = 'Run the current file' })

--[[ :ConvertJSON turns a JS object literal into JSON (quote keys, double quotes) ]]
command('ConvertJSON', function(opts)
    local range = opts.line1 .. ',' .. opts.line2
    vim.cmd(range .. [[s/\v(\w+):/"\1":/ge]])
    vim.cmd(range .. [[s/'/"/ge]])
end, { range = true, desc = 'Convert a JS object literal to JSON' })

--[[ Windows only: search the whole D: drive ]]
if vim.g.is_windows then
    command('FZF', function()
        Snacks.picker.files({
            hidden = true,
            cwd = 'D:/',
            follow = true,
            ignored = true,
            -- stylua: ignore
            exclude = {
                '$RECYCLE.BIN', '.bun', '.cache', '.expo', '.git', '.local', '.logseq', '.obsidian', '.pm2',
                '.prettierd', '.zsh', 'CrashDumps', 'Edge Extension', 'Games', 'go', 'go-build', 'gopls',
                'Microsoft', 'Mongodb Compass', 'node-gyp', 'node_modules', 'NoSQLBooster', 'nvim-data',
                'obsidian', 'Packages', 'Postman', 'powerlevel10k', 'PowerShell', 'Rainmeter', 'raycast-x',
                'scoop', 'Softdeluxe', 'target', 'Temp', 'tlrc', 'TV', 'uv', 'venv', 'wezterm', 'Windows',
                'WindowsPowerShell', 'ZenProfile', 'zig',
            },
        })
    end, {})
end

--[[ :TableWrap word-wraps every markdown table in the buffer (config/tablewrap.lua) ]]
command('TableWrap', function()
    local tw = require('config.tablewrap')
    local view = vim.fn.winsaveview()
    vim.api.nvim_buf_set_lines(0, 0, -1, false, tw.format(vim.api.nvim_buf_get_lines(0, 0, -1, false), tw.width()))
    vim.fn.winrestview(view)
end, { desc = 'Word-wrap every markdown table in the buffer' })

--[[ :TableNew 2x3, :TableAddRow [n], :TableAddCol [n] (config/tablewrap.lua) ]]
command('TableNew', function(opts)
    local r, c = opts.args:match('^(%d+)%s*[xX*]%s*(%d+)$')
    if not r then return vim.notify('Usage: :TableNew 2x3  (rows x columns)', vim.log.levels.WARN) end
    require('config.tablewrap').new(tonumber(r), tonumber(c))
end, { nargs = 1, desc = 'Insert a rows x columns table below the cursor' })
command('TableAddRow', function(opts) require('config.tablewrap').add('row', tonumber(opts.args)) end, {
    nargs = '?',
    desc = 'Add a table row below the cursor, or as body row [n]',
})
command('TableAddCol', function(opts) require('config.tablewrap').add('col', tonumber(opts.args)) end, {
    nargs = '?',
    desc = 'Add a table column right of the cursor, or as column [n]',
})
