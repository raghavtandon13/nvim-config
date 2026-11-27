-- Theme, statusline, messages, key hints, and on-screen helpers.

-- Messages noice should drop. `find` is a Lua pattern, so escape - [ ] . ( ) %
local hidden_messages = {
    { event = 'notify', find = 'No information available' },
    { event = 'notify', find = 'Config Change Detected' },
    { event = 'notify', find = 'There were issues reported' },
    { event = 'notify', find = 'Client stylua quit' },
    { event = 'notify', find = 'Client biome quit' },
    { event = 'msg_show', find = 'fewer lines' },
    { event = 'msg_show', find = 'is deprecated' },
    { event = 'msg_show', find = '%[supermaven%-nvim%]' },
    { event = 'msg_show', find = 'Query error' },
    { event = 'msg_show', find = '^[^-]+-query-20[^-]+$' },
}

return {

    {
        'Aejkatappaja/cendre',
        lazy = false,
        priority = 1000,
        enabled = false,
        config = function()
            require('cendre').setup({
                background = 'soft', -- "hard" | "medium" | "soft"
                transparent = true,
                italic_virtual_text = false,
            })
            vim.cmd.colorscheme('cendre')
        end,
    },

    {
        'rose-pine/neovim',
        name = 'rose-pine',
        lazy = false,
        priority = 1000,
        config = function()
            require('rose-pine').setup({
                styles = { italic = false, transparency = true },
                highlight_groups = { Comment = { blend = 100, italic = true } },
            })
            vim.cmd.colorscheme('rose-pine-main')
        end,
    },
    {
        'nvim-lualine/lualine.nvim',
        event = 'VeryLazy',
        dependencies = { 'linrongbin16/lsp-progress.nvim' },
        -- A function, so the requires below wait until lualine actually loads
        opts = function()
            local orange = { fg = '#ff9e64' }
            local colors = {
                green = '#a9b665',
                white = '#c6c6c6',
                surface = '#313244',
                black = '#080808',
                pink = '#ff5189',
                blue = '#799dd9',
                red = '#ea6962',
            }
            local theme = {
                normal = {
                    a = { fg = colors.blue, bg = colors.surface },
                    b = { fg = colors.white, bg = colors.black },
                    c = { fg = colors.white },
                    y = { fg = colors.white, bg = colors.black },
                },
                insert = { a = { fg = colors.black, bg = colors.green } },
                visual = { a = { fg = colors.black, bg = colors.red } },
                replace = { a = { fg = colors.black, bg = colors.pink } },
                inactive = {
                    a = { fg = colors.white, bg = colors.black },
                    b = { fg = colors.white, bg = colors.black },
                    c = { fg = colors.white },
                },
            }

            -- local theme = 'auto' -- Redraw as soon as LSP progress changes, not on the 1s timer
            vim.api.nvim_create_autocmd('User', {
                group = vim.api.nvim_create_augroup('lualine_lsp_progress', { clear = true }),
                pattern = 'LspProgressStatusUpdated',
                callback = function() require('lualine').refresh() end,
            })

            -- MODE | branch, AI spinner, project, selection, diagnostics, diff,
            -- code-action bulb, macro recording | search count | LSP progress | buffers
            return {
                options = {
                    component_separators = '|',
                    -- Nerd Font glyphs as escapes so editors/tools can't silently strip them
                    -- Rounded caps only on the two filled blocks (mode, buffers). Every
                    -- other section is transparent, and a cap between two transparent
                    -- sections has no colour to take, so it fell back to StatusLine grey.
                    section_separators = '',
                    theme = theme,
                },
                sections = {
                    lualine_a = {
                        {
                            'mode',
                            fmt = function(str) return ' ' .. str:sub(1, 1) end,
                            separator = { right = '\u{E0B4}' },
                        },
                    },
                    lualine_b = {
                        'branch',
                        { require('components.codecompanion_spinner'), color = orange },
                        {
                            function() return require('config.util').project_name() end,
                            color = { fg = orange.fg, gui = 'italic' },
                        },
                        'selectioncount',
                        {
                            'diagnostics',
                            symbols = {
                                error = '\u{F057} ',
                                warn = '\u{F071} ',
                                info = '\u{F05A} ',
                                hint = '\u{F0EB} ',
                            },
                        },
                        {
                            'diff',
                            symbols = { added = '\u{F0FE} ', modified = '\u{F14B} ', removed = '\u{F146} ' },
                            source = function()
                                local gs = vim.b.gitsigns_status_dict
                                if gs then return { added = gs.added, modified = gs.changed, removed = gs.removed } end
                            end,
                        },
                        { function() return require('nvim-lightbulb').get_status_text() end, color = orange },
                        {
                            function() return require('noice').api.status.mode.get():match('recording @%a') or '' end,
                            cond = function() return package.loaded.noice and require('noice').api.status.mode.has() end,
                            color = orange,
                        },
                    },
                    lualine_c = {},
                    lualine_x = { { 'searchcount', color = orange } },
                    lualine_y = { function() return require('lsp-progress').progress() end },
                    lualine_z = {
                        {
                            'buffers',
                            separator = { left = '\u{E0B6}' },
                            symbols = { alternate_file = '', directory = '', modified = ' ●' },
                        },
                    },
                },
                extensions = { 'lazy', 'mason', 'oil' },
                refresh = { statusline = 1000 },
            }
        end,
    },

    {
        'linrongbin16/lsp-progress.nvim',
        lazy = true,
        opts = {
            spinner = {
                '●∙∙',
                '∙●∙',
                '∙∙●',
                '∙●∙',
                '●∙∙',
                '∙●∙',
                '∙∙●',
                '∙●∙',
            },
            client_format = function(client_name, spinner, series_messages)
                return #series_messages > 0 and '[' .. client_name .. '] ' .. spinner or nil
            end,
            format = function(messages) return table.concat(messages) end,
        },
    },

    {
        'folke/noice.nvim',
        event = 'VeryLazy',
        dependencies = { 'MunifTanjim/nui.nvim' },
        keys = {
            { '<leader>n', '<cmd>NoiceAll<CR>', desc = 'Message history' },
        },
        opts = {
            cmdline = { enabled = true, view = 'cmdline' },
            routes = vim.tbl_map(
                function(filter) return { filter = filter, opts = { skip = true } } end,
                hidden_messages
            ),
            lsp = {
                progress = { enabled = false }, -- lsp-progress shows it in the statusline
                override = {
                    ['cmp.entry.get_documentation'] = true,
                    ['vim.lsp.util.convert_input_to_markdown_lines'] = true,
                    ['vim.lsp.util.stylize_markdown'] = true,
                },
            },
            presets = { lsp_doc_border = true, long_message_to_split = true, inc_rename = true },
            views = {
                mini = {
                    border = { style = 'rounded' },
                    position = { row = -2 },
                    win_options = { winblend = 0, winhighlight = { FloatBorder = 'Blue' } },
                },
            },
        },
    },

    {
        'folke/which-key.nvim',
        keys = { '<leader>' },
        opts = {
            expand = 1,
            preset = 'helix',
            win = { border = 'single' },
            icons = { mappings = false },
            spec = {
                { '<leader>a', group = 'AI' },
                { '<leader>b', group = 'Buffer' },
                { '<leader>c', group = 'Code' },
                { '<leader>d', group = 'Diagnostics' },
                { '<leader>g', group = 'Git', mode = { 'n', 'v' } },
                { '<leader>M', group = 'Mongo' },
                { '<leader>r', group = 'Rename' },
                { '<leader>s', group = 'Search' },
                { '<leader>t', group = 'Toggle' },
            },
        },
    },

    {
        'rachartier/tiny-inline-diagnostic.nvim',
        event = 'VimEnter',
        priority = 1000,
        keys = {
            {
                '<leader>te',
                function() require('tiny-inline-diagnostic').toggle() end,
                desc = 'Toggle inline diagnostics',
            },
        },
        config = function()
            require('tiny-inline-diagnostic').setup({
                preset = 'modern',
                transparent_cursorline = true,
                transparent_bg = false,
                options = {
                    show_all_diags_on_cursorline = true,
                    overflow = { mode = 'wrap', padding = 10 },
                    break_line = { enabled = true, after = 30 },
                    multilines = { enabled = true, always_show = true },
                    show_source = { enabled = true },
                },
            })
            vim.diagnostic.config({ virtual_text = false }) -- this plugin draws them instead
        end,
    },

    {
        'kosayoda/nvim-lightbulb',
        opts = {
            sign = { enabled = false },
            status_text = { enabled = true, text = '󱐋', text_unavailable = '' }, -- shown in lualine
            autocmd = { enabled = true },
        },
    },

    {
        'catgoose/nvim-colorizer.lua',
        event = 'BufReadPre',
        opts = {
            filetypes = { '*', cmp_docs = { always_update = true } },
            user_default_options = {
                mode = 'virtualtext',
                names = true,
                virtualtext_inline = 'before',
                tailwind = 'both',
                tailwind_opts = { update_names = true },
            },
        },
    },

    {
        'tzachar/highlight-undo.nvim',
        event = 'VeryLazy',
        opts = {
            undo = { mode = 'n', lhs = 'u', map = 'undo', hlgroup = 'HighlightUndo' },
            redo = { mode = 'n', lhs = '<C-r>', map = 'redo', hlgroup = 'HighlightRedo' },
        },
    },

    { 'nvim-tree/nvim-web-devicons', opts = {} },
}
