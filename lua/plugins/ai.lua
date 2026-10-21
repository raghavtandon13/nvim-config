-- AI: CodeCompanion chat (<leader>aa), Supermaven inline completion, pi.nvim.
-- These overlap; see the cleanup notes before adding a fourth.
return {
    {
        'olimorris/codecompanion.nvim',
        event = 'VeryLazy',
        keys = {
            { '<leader>aa', '<cmd>CodeCompanionChat<CR>', desc = 'AI chat' },
        },
        dependencies = {
            'nvim-lua/plenary.nvim',
            'nvim-treesitter/nvim-treesitter',
            'echasnovski/mini.diff', -- shows CodeCompanion's edits, see git.lua
        },
        opts = {
            strategies = {
                chat = { slash_commands = { file = { opts = { provider = 'snacks' } } } },
            },
            display = {
                action_palette = { provider = 'snacks' },
                diff = { provider = 'mini_diff' },
                chat = { show_header_separator = true, show_token_count = false },
            },
        },
    },

    { 'supermaven-inc/supermaven-nvim', event = 'InsertEnter', opts = {} },

    {
        'pablopunk/pi.nvim',
        opts = { provider = 'opencode', model = 'big-pickle' },
    },
}
