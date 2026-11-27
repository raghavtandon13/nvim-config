-- Moving around, editing text, splits, folds, files.
local function splits(fn)
    return function() require('smart-splits')[fn]() end
end

return {
    --[[ Windows and splits ]]
    {
        'mrjones2014/smart-splits.nvim',
        opts = {},
        keys = {
            { '<C-h>', splits('move_cursor_left'), desc = 'Window left' },
            { '<C-j>', splits('move_cursor_down'), desc = 'Window down' },
            { '<C-k>', splits('move_cursor_up'), desc = 'Window up' },
            { '<C-l>', splits('move_cursor_right'), desc = 'Window right' },
            { '<M-,>', splits('resize_left'), desc = 'Resize split left' },
            { '<M-.>', splits('resize_right'), desc = 'Resize split right' },
            { '<M-/>', splits('resize_down'), desc = 'Resize split down' },
            { '<M-;>', splits('resize_up'), desc = 'Resize split up' },
            { '<leader>bh', splits('swap_buf_left'), desc = 'Swap buffer left' },
            { '<leader>bj', splits('swap_buf_down'), desc = 'Swap buffer down' },
            { '<leader>bk', splits('swap_buf_up'), desc = 'Swap buffer up' },
            { '<leader>bl', splits('swap_buf_right'), desc = 'Swap buffer right' },
        },
    },

    --[[ Files ]]
    {
        'stevearc/oil.nvim',
        lazy = false, -- replaces netrw, so it must be ready for `nvim <dir>`
        dependencies = { 'nvim-tree/nvim-web-devicons' },
        keys = {
            { '<leader>e', function() require('oil').open_float(vim.fn.expand('%:h')) end, desc = 'File explorer' },
        },
        opts = {
            keymaps = { q = { 'actions.close', mode = 'n' } },
            float = { border = 'rounded', padding = 2, max_width = 0.4, max_height = 0.8 },
        },
    },
    { 'swaits/tiny-mkpath.nvim', opts = {} }, -- create missing folders on :w
    { 'iamyoki/buffer-reopen.nvim', opts = {} },

    --[[ Jumping and multi-cursor ]]
    {
        'folke/flash.nvim',
        event = 'VeryLazy',
        opts = {},
        keys = {
            { 'x', function() require('flash').jump() end, mode = { 'n', 'x', 'o' }, desc = 'Flash jump' },
        },
    },
    { 'mg979/vim-visual-multi', branch = 'master', event = 'VeryLazy' },

    --[[ Text editing ]]
    { 'echasnovski/mini.pairs', version = '*', event = 'VeryLazy', opts = {} },
    { 'echasnovski/mini.surround', version = '*', event = 'VeryLazy', opts = {} },
    {
        'echasnovski/mini.move',
        version = '*',
        event = 'VeryLazy',
        opts = {
            mappings = {
                left = '<C-M-left>',
                right = '<C-M-right>',
                up = '<C-M-up>',
                down = '<C-M-down>',
                line_left = '<C-M-left>',
                line_right = '<C-M-right>',
                line_up = '<C-M-up>',
                line_down = '<C-M-down>',
            },
        },
    },
    {
        'Wansmer/treesj',
        keys = { { '<leader>m', function() require('treesj').toggle() end, desc = 'Split/join block' } },
        -- Its defaults also map <leader>s and <leader>j, which clash with the search group
        opts = { use_default_keymaps = false, max_join_length = 20201120 },
    },
    {
        'smjonas/inc-rename.nvim',
        cmd = 'IncRename',
        keys = { { '<leader>rn', ':IncRename ', desc = 'Rename symbol' } },
        opts = {},
    },

    --[[ Comments ]]
    {
        'folke/ts-comments.nvim',
        event = 'VeryLazy',
        opts = { lang = { tsx = { jsx_self_closing_element = '{/* %s */}' } } },
    },
    {
        'folke/todo-comments.nvim', -- search them with <leader>st
        event = 'VeryLazy',
        dependencies = { 'nvim-lua/plenary.nvim' },
        opts = {
            signs = true,
            keywords = { NOTE = { icon = ' ', color = 'hint', alt = { 'todo' } } },
        },
    },

    --[[ Folds ]]
    {
        'kevinhwang91/nvim-ufo',
        event = 'BufRead',
        dependencies = { 'kevinhwang91/promise-async' },
        keys = {
            { 'zM', function() require('ufo').closeAllFolds() end, desc = 'Close all folds' },
            { 'zR', function() require('ufo').openAllFolds() end, desc = 'Open all folds' },
        },
        opts = {
            -- Folded line shows its text, then " 󰁂 <n> " for the hidden line count
            fold_virt_text_handler = function(virt_text, lnum, end_lnum, width, truncate)
                local result = {}
                local suffix = (' 󰁂 %d '):format(end_lnum - lnum)
                local target_width = width - vim.fn.strdisplaywidth(suffix)
                local cur_width = 0
                for _, chunk in ipairs(virt_text) do
                    local text = chunk[1]
                    local chunk_width = vim.fn.strdisplaywidth(text)
                    if target_width > cur_width + chunk_width then
                        table.insert(result, chunk)
                    else
                        text = truncate(text, target_width - cur_width)
                        table.insert(result, { text, chunk[2] })
                        chunk_width = vim.fn.strdisplaywidth(text)
                        if cur_width + chunk_width < target_width then
                            suffix = suffix .. (' '):rep(target_width - cur_width - chunk_width)
                        end
                        break
                    end
                    cur_width = cur_width + chunk_width
                end
                table.insert(result, { suffix, 'MoreMsg' })
                return result
            end,
        },
    },

    --[[ Terminal ]]
    {
        'mikesmithgh/kitty-scrollback.nvim',
        lazy = true,
        cmd = {
            'KittyScrollbackGenerateKittens',
            'KittyScrollbackCheckHealth',
            'KittyScrollbackGenerateCommandLineEditing',
        },
        event = { 'User KittyScrollbackLaunch' },
        opts = {},
    },
    {
        'kova1max/float-claude.nvim',
        opts = {},
    },
}
