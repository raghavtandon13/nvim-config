-- Git: gitsigns for hunks and blame, neogit (<leader>gg) for the full UI,
-- diffview for history.
return {
    {
        'lewis6991/gitsigns.nvim',
        event = 'BufRead',
        opts = {
            signs = {
                add = { text = '▎' },
                change = { text = '▎' },
                delete = { text = '▁' },
                topdelete = { text = '▔' },
                changedelete = { text = '▎' },
                untracked = { text = '┆' },
            },
            signs_staged = {
                add = { text = '▎' },
                change = { text = '▎' },
                delete = { text = '▁' },
                topdelete = { text = '▔' },
                changedelete = { text = '▎' },
            },
            preview_config = { border = 'rounded', style = 'minimal', relative = 'cursor' },
            on_attach = function(bufnr)
                local gs = require('gitsigns')
                local function map(mode, lhs, rhs, desc) vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, desc = desc }) end
                local function selection() return { vim.fn.line('.'), vim.fn.line('v') } end

                -- In diff mode ]c/[c keep their built-in meaning
                map({ 'n', 'v' }, ']c', function()
                    if vim.wo.diff then return vim.cmd.normal({ ']c', bang = true }) end
                    gs.nav_hunk('next')
                end, 'Next hunk')
                map({ 'n', 'v' }, '[c', function()
                    if vim.wo.diff then return vim.cmd.normal({ '[c', bang = true }) end
                    gs.nav_hunk('prev')
                end, 'Previous hunk')
                map({ 'o', 'x' }, 'ih', gs.select_hunk, 'Select hunk')

                -- Hunks. Staging a staged hunk unstages it.
                map('n', '<leader>gs', gs.stage_hunk, 'Stage/unstage hunk')
                map('v', '<leader>gs', function() gs.stage_hunk(selection()) end, 'Stage/unstage lines')
                map('n', '<leader>gr', gs.reset_hunk, 'Reset hunk')
                map('v', '<leader>gr', function() gs.reset_hunk(selection()) end, 'Reset lines')
                map('n', '<leader>gp', gs.preview_hunk, 'Preview hunk')

                -- Whole buffer
                map('n', '<leader>gS', gs.stage_buffer, 'Stage buffer')
                map('n', '<leader>gR', gs.reset_buffer, 'Reset buffer')
                map('n', '<leader>gd', gs.diffthis, 'Diff against index')
                map('n', '<leader>gD', function() gs.diffthis('~') end, 'Diff against last commit')

                -- Blame
                map('n', '<leader>gb', function() gs.blame_line({ full = false }) end, 'Blame line')
                map('n', '<leader>tb', gs.toggle_current_line_blame, 'Toggle line blame')
                map('n', '<leader>td', gs.preview_hunk_inline, 'Show deleted lines inline')
            end,
        },
    },

    {
        'TimUntersberger/neogit',
        cmd = 'Neogit',
        keys = { { '<leader>gg', '<cmd>Neogit<cr>', desc = 'Neogit' } },
        dependencies = { 'sindrets/diffview.nvim' },
        opts = {
            kind = 'vsplit',
            signs = {
                section = { '', '' },
                item = { '', '' },
                hunk = { '', '' },
            },
            integrations = { snacks = true },
            mappings = {
                commit_editor = { ['<c-p>'] = 'PrevMessage', ['<c-n>'] = 'NextMessage' },
            },
        },
    },
    {
        'sindrets/diffview.nvim',
        cmd = { 'DiffviewOpen', 'DiffviewFileHistory' },
        keys = {
            { '<leader>gh', '<cmd>DiffviewFileHistory %<cr>', desc = 'File history' },
            { '<leader>gh', ":'<,'>DiffviewFileHistory<cr>", mode = 'v', desc = 'History of selected lines' },
            {
                '<leader>gf',
                function()
                    vim.ui.input({ prompt = 'Search file history: ' }, function(s)
                        if s and s ~= '' then vim.cmd.DiffviewFileHistory({ '%', '-S' .. s:gsub(' ', '\\ ') }) end
                    end)
                end,
                desc = 'Find string in file history',
            },
            { '<leader>gq', '<cmd>DiffviewClose<cr>', desc = 'Close diffview' },
        },
    },
}
