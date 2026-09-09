-- CodeCompanion with my changes
return {
    {
        'olimorris/codecompanion.nvim',
        enabled = true,
        event = 'VeryLazy',
        opts = {
            strategies = {
                chat = {
                    slash_commands = {
                        file = {
                            opts = {
                                provider = 'snacks',
                            },
                        },
                    },
                },
            },
            display = {
                action_palette = {
                    provider = 'snacks',
                },
                diff = {
                    provider = 'mini_diff',
                },
                chat = {
                    show_header_separator = true,
                    show_token_count = false,
                },
            },
        },
        dependencies = {
            'nvim-lua/plenary.nvim',
            'nvim-treesitter/nvim-treesitter',
            {
                'nvim-lualine/lualine.nvim',
                otps = {},
            },
            {
                'echasnovski/mini.diff',
                version = '*',
                opts = {
                    view = {
                        style = 'sign',
                        signs = {
                            delete = '_',
                            add = '+',
                            change = '~',
                        },
                    },
                },
            },
        },
    },
}
