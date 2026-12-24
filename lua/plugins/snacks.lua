-- snacks.nvim: pickers (<leader>s, <leader><space>), dashboard, big-file
-- handling, image preview, indent guides.
local function root() return require('config.util').project_root() end

local search_keys = {
    { '<leader><space>', function() Snacks.picker.files({ cwd = root() }) end, desc = 'Find files (project)' },
    { '<leader>,', function() Snacks.picker.buffers() end, desc = 'Open buffers' },
    { '<leader>?', function() Snacks.picker.recent() end, desc = 'Recent files' },
    { '<leader>s/', function() Snacks.picker.grep_buffers() end, desc = 'Grep open buffers' },
    { '<leader>sd', function() Snacks.picker.diagnostics() end, desc = 'Diagnostics' },
    { '<leader>sg', function() Snacks.picker.grep({ cwd = root() }) end, desc = 'Grep (project)' },
    { '<leader>sh', function() Snacks.picker.help() end, desc = 'Help' },
    { '<leader>sc', function() Snacks.picker.colorschemes() end, desc = 'Colorscheme' },
    { '<leader>sn', function() Snacks.picker.files({ cwd = vim.fn.stdpath('config') }) end, desc = 'Neovim config' },
    { '<leader>ss', function() Snacks.picker.pickers() end, desc = 'All pickers' },
    { '<leader>st', function() Snacks.picker.todo_comments() end, desc = 'TODO comments' },
    { '<leader>sw', function() Snacks.picker.grep_word() end, desc = 'Grep word under cursor' },
    { '<leader>ba', function() Snacks.bufdelete.other() end, desc = 'Close other buffers' },
    { '<leader>gc', function() Snacks.picker.git_status() end, desc = 'Changed files' },
}
if vim.g.is_windows then
    vim.list_extend(search_keys, {
        { '<leader>sa', '<cmd>FZF<CR>', desc = 'All files on D:' },
        { '<leader>so', function() Snacks.picker.files({ cwd = 'D:/Notes' }) end, desc = 'Notes' },
    })
end

local dashboard_keys = {
    { icon = ' ', key = 't', desc = 'TODOs', action = function() Snacks.picker.todo_comments() end },
    { icon = ' ', key = 'f', desc = 'Find File', action = ":lua Snacks.dashboard.pick('files')" },
    { icon = ' ', key = 'n', desc = 'New File', action = ':ene | startinsert' },
    { icon = ' ', key = 'g', desc = 'Find Text', action = ":lua Snacks.dashboard.pick('live_grep')" },
    { icon = ' ', key = 'r', desc = 'Recent Files', action = ":lua Snacks.dashboard.pick('oldfiles')" },
    {
        icon = ' ',
        key = 'c',
        desc = 'Config',
        action = ":lua Snacks.dashboard.pick('files', {cwd = vim.fn.stdpath('config')})",
    },
    { icon = ' ', key = 's', desc = 'Restore Session', section = 'session' },
    { icon = '󰒲 ', key = 'L', desc = 'Lazy', action = ':Lazy', enabled = package.loaded.lazy ~= nil },
    { icon = ' ', key = 'q', desc = 'Quit', action = ':qa' },
}

return {
    {
        'folke/snacks.nvim',
        -- snacks wants to load at startup: bigfile/quickfile act on the first
        -- file you open, which a VeryLazy load is too late for
        lazy = false,
        priority = 1000,
        keys = search_keys,
        opts = {
            bigfile = { enabled = true },
            image = { enabled = true },
            indent = { enabled = true, scope = { enabled = false } },
            input = { enabled = true },
            -- Neovide-like smooth scroll: ~0.3s ease-out, faster when a key is held
            scroll = {
                enabled = true,
                animate = { duration = { step = 10, total = 300 }, easing = 'outQuad' },
                animate_repeat = { delay = 100, duration = { step = 5, total = 80 }, easing = 'linear' },
            },
            notifier = { enabled = false },
            quickfile = { enabled = true },
            terminal = { enabled = false },
            dashboard = {
                preset = { keys = dashboard_keys },
                sections = {
                    { pane = 1, { section = 'header', gap = 0, padding = 1 }, { section = 'keys', gap = 0 } },
                },
            },
            picker = {
                layout = 'custom',
                layouts = {
                    -- A bottom panel: input on top, list on the left, preview on the right
                    custom = {
                        preview = 'main',
                        layout = {
                            box = 'vertical',
                            position = 'bottom',
                            width = 0,
                            height = 0.4,
                            border = 'none',
                            backdrop = false,
                            title = ' {title} {live} {flags}',
                            title_pos = 'left',
                            { win = 'input', height = 1, border = 'bottom' },
                            {
                                box = 'horizontal',
                                { win = 'list', border = 'none' },
                                { win = 'preview', title = '{preview}', width = 0.6, border = 'left' },
                            },
                        },
                    },
                },
                actions = {
                    -- <F1> in a grep picker flips between case-sensitive and ignore-case
                    toggle_live_case_sens = function(picker)
                        if picker.case_sens == nil then picker.case_sens = true end
                        picker.opts.args = { picker.case_sens and '--case-sensitive' or '--ignore-case' }
                        picker.case_sens = not picker.case_sens
                        picker:find({ refresh = true })
                    end,
                },
                win = {
                    input = {
                        keys = {
                            ['<F1>'] = { 'toggle_live_case_sens', mode = { 'i', 'n' } },
                            ['<C-x>'] = { 'edit_vsplit', mode = { 'i', 'n' } },
                            ['<C-d>'] = { 'bufdelete', mode = { 'i', 'n' } },
                        },
                    },
                },
            },
        },
    },
}
