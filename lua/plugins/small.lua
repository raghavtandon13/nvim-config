return {
    -- lazy.nvim
    {
        'r4ppz/lspeek.nvim',
        opts = {
            select_first = false,
            stack_limit = 5,
            window = {
                width = 70,
                border = 'single',
                height = 15,
            },
            keymaps = {
                vsplit = 'v',
                tab = 't',
                enter = '<CR>',
                close = 'q',
                split = 's',
            },
        },
        keys = {
            {
                'gD',
                function() require('lspeek').peek_definition() end,
                desc = 'Peek Definition (lspeek)',
            },
            {
                'gT',
                function() require('lspeek').peek_type_definition() end,
                desc = 'Peek Type Definition (lspeek)',
            },
        },
    },
    {
        'arminveres/md-pdf.nvim',
        branch = 'main',
        lazy = true,
        keys = {
            {
                '<leader>,',
                function() require('md-pdf').convert_md_to_pdf() end,
                desc = 'Markdown preview',
            },
        },
        opts = {
            -- pdflatex is not installed; typst is, and it is much faster
            pdf_engine = 'typst',
            highlight = 'tango',
            toc = false,
            -- Typst wants `margin` as a map, which `-V` cannot express,
            -- so page setup lives in ~/.config/pandoc/md-pdf.yaml
            pandoc_user_args = {
                '--metadata-file=' .. vim.fn.expand('~/.config/pandoc/md-pdf.yaml'),
            },
        },
    },
    {
        'iamcco/markdown-preview.nvim',
        build = 'cd app && yarn install',
        cmd = {
            'MarkdownPreviewToggle',
            'MarkdownPreview',
            'MarkdownPreviewStop',
        },
        init = function()
            vim.g.mkdp_filetypes = {
                'markdown',
            }
        end,
        ft = {
            'markdown',
        },
    },
    {
        'mikesmithgh/kitty-scrollback.nvim',
        lazy = true,
        enabled = true,
        cmd = {
            'KittyScrollbackGenerateKittens',
            'KittyScrollbackCheckHealth',
            'KittyScrollbackGenerateCommandLineEditing',
        },
        event = {
            'User KittyScrollbackLaunch',
        },
        config = function() require('kitty-scrollback').setup() end,
    },
    {
        'swaits/tiny-mkpath.nvim',
        opts = {},
    },
    {
        'swaits/tiny-spark.nvim',
        otps = {},
    },
    {
        'cameron-wags/rainbow_csv.nvim',
        config = true,
        ft = {
            'csv',
            'tsv',
            'csv_semicolon',
            'csv_whitespace',
            'csv_pipe',
            'rfc_csv',
            'rfc_semicolon',
        },
        cmd = {
            'RainbowDelim',
            'RainbowDelimSimple',
            'RainbowDelimQuoted',
            'RainbowMultiDelim',
        },
    },
    {
        'catgoose/nvim-colorizer.lua',
        event = 'BufReadPre',
        opts = {
            filetypes = {
                '*',
                cmp_docs = {
                    always_update = true,
                },
            },
            user_default_options = {
                mode = 'virtualtext',
                names = true,
                virtualtext_inline = 'before',
                tailwind = 'both',
                tailwind_opts = {
                    update_names = true,
                },
            },
        },
    },
    {
        'echasnovski/mini.misc',
        version = '*',
        opts = {},
    },
    {
        'echasnovski/mini.move',
        version = '*',
        event = 'VeryLazy',
        opts = {
            mappings = {
                right = '<C-M-right>',
                left = '<C-M-left>',
                line_up = '<C-M-up>',
                down = '<C-M-down>',
                up = '<C-M-up>',
                line_down = '<C-M-down>',
                line_right = '<C-M-right>',
                line_left = '<C-M-left>',
            },
        },
    },
    {
        'echasnovski/mini.pairs',
        version = '*',
        event = 'VeryLazy',
        opts = {},
    },
    {
        'echasnovski/mini.surround',
        version = '*',
        event = 'VeryLazy',
        opts = {},
    },
    {
        'folke/flash.nvim',
        event = 'VeryLazy',
        opts = {},
        keys = {
            {
                'x',
                mode = {
                    'n',
                    'x',
                    'o',
                },
                function() require('flash').jump() end,
                desc = 'flash',
            },
        },
    },
    {
        'folke/noice.nvim',
        event = 'VeryLazy',
        dependencies = {
            'MunifTanjim/nui.nvim',
        },
        opts = {
            cmdline = {
                enabled = true,
                view = 'cmdline',
            },
            routes = {
                {
                    filter = {
                        event = 'notify',
                        find = 'No information available',
                    },
                    opts = {
                        skip = true,
                    },
                },
                {
                    filter = {
                        event = 'notify',
                        find = 'Config Change Detected',
                    },
                    opts = {
                        skip = true,
                    },
                },
                {
                    filter = {
                        event = 'notify',
                        find = 'There were issues reported',
                    },
                    opts = {
                        skip = true,
                    },
                },
                {
                    filter = {
                        event = 'notify',
                        find = 'Client stylua quit',
                    },
                    opts = {
                        skip = true,
                    },
                },
                {
                    filter = {
                        event = 'notify',
                        find = 'Client biome quit',
                    },
                    opts = {
                        skip = true,
                    },
                },
                {
                    filter = {
                        event = 'msg_show',
                        any = {
                            {
                                find = 'fewer lines',
                            },
                        },
                    },
                    opts = {
                        skip = true,
                    },
                },
                {
                    filter = {
                        event = 'msg_show',
                        any = {
                            {
                                find = 'is deprecated',
                            },
                        },
                    },
                    opts = {
                        skip = true,
                    },
                },
                {
                    filter = {
                        event = 'msg_show',
                        any = {
                            {
                                find = '[supermaven-nvim]',
                            },
                        },
                    },
                    opts = {
                        skip = true,
                    },
                },
                {
                    filter = {
                        event = 'error',
                        find = 'Query error',
                    },
                    opts = {
                        skip = true,
                    },
                },
                {
                    filter = {
                        event = 'msg_show',
                        any = {
                            {
                                find = '^[^-]+-query-20[^-]+$',
                            },
                        },
                    },
                    opts = {
                        skip = true,
                    },
                },
            },
            lsp = {
                progress = {
                    enabled = false,
                },
                override = {
                    ['cmp.entry.get_documentation'] = true,
                    ['vim.lsp.util.convert_input_to_markdown_lines'] = true,
                    ['vim.lsp.util.stylize_markdown'] = true,
                },
            },
            presets = {
                lsp_doc_border = true,
                long_message_to_split = true,
                inc_rename = true,
            },
            views = {
                mini = {
                    border = {
                        style = 'rounded',
                    },
                    win_options = {
                        winblend = 0,
                        winhighlight = {
                            FloatBorder = 'Blue',
                        },
                    },
                    position = {
                        row = -2,
                    },
                },
            },
        },
    },
    {
        'folke/snacks.nvim',
        event = 'VeryLazy',
        priority = 1000,
        opts = {
            bigfile = {
                enabled = true,
            },
            input = {
                enabled = true,
            },
            image = {
                enabled = true,
            },
            indent = {
                enabled = true,
                scope = {
                    enabled = false,
                },
            },
            notifier = {
                enabled = false,
            },
            quickfile = {
                enabled = true,
            },
            terminal = {
                enabled = false,
            },
            dashboard = {
                preset = {
                    keys = {
                        {
                            icon = ' ',
                            action = ':Todo',
                            desc = 'TODOs',
                            key = 't',
                        },
                        {
                            icon = ' ',
                            action = ":lua Snacks.dashboard.pick('files')",
                            desc = 'Find File',
                            key = 'f',
                        },
                        {
                            icon = ' ',
                            action = ':ene | startinsert',
                            desc = 'New File',
                            key = 'n',
                        },
                        {
                            icon = ' ',
                            action = ":lua Snacks.dashboard.pick('live_grep')",
                            desc = 'Find Text',
                            key = 'g',
                        },
                        {
                            icon = ' ',
                            action = ":lua Snacks.dashboard.pick('oldfiles')",
                            desc = 'Recent Files',
                            key = 'r',
                        },
                        {
                            icon = ' ',
                            action = ":lua Snacks.dashboard.pick('files', {cwd = vim.fn.stdpath('config')})",
                            desc = 'Config',
                            key = 'c',
                        },
                        {
                            icon = ' ',
                            section = 'session',
                            desc = 'Restore Session',
                            key = 's',
                        },
                        {
                            key = 'L',
                            icon = '󰒲 ',
                            action = ':Lazy',
                            desc = 'Lazy',
                            enabled = package.loaded.lazy ~= nil,
                        },
                        {
                            icon = ' ',
                            action = ':qa',
                            desc = 'Quit',
                            key = 'q',
                        },
                    },
                },
                sections = {
                    {
                        {
                            gap = 0,
                            padding = 1,
                            section = 'header',
                        },
                        {
                            gap = 0,
                            section = 'keys',
                        },
                        pane = 1,
                    },
                },
            },
            picker = {
                layout = 'custom',
                layouts = {
                    custom = {
                        preview = 'main',
                        layout = {
                            {
                                win = 'input',
                                border = 'bottom',
                                height = 1,
                            },
                            {
                                {
                                    win = 'list',
                                    border = 'none',
                                },
                                {
                                    win = 'preview',
                                    title = '{preview}',
                                    width = 0.6,
                                    border = 'left',
                                },
                                box = 'horizontal',
                            },
                            width = 0,
                            title = ' {title} {live} {flags}',
                            title_pos = 'left',
                            backdrop = false,
                            position = 'bottom',
                            border = 'none',
                            height = 0.4,
                            box = 'vertical',
                        },
                    },
                },
                actions = {
                    toggle_live_case_sens = function(picker)
                        picker.opts.args = picker.opts.args or {}
                        picker.case_sens = picker.case_sens == nil and true or picker.case_sens

                        if picker.case_sens then
                            picker.opts.args = {
                                '--case-sensetive',
                            }
                        else
                            picker.opts.args = {
                                '--ignore-case',
                            }
                        end

                        picker.case_sens = not picker.case_sens

                        picker:find({
                            refresh = true,
                        })
                    end,
                },
                win = {
                    input = {
                        keys = {
                            ['<F1>'] = {
                                'toggle_live_case_sens',
                                mode = {
                                    'i',
                                    'n',
                                },
                            },
                            ['<C-x>'] = {
                                'edit_vsplit',
                                mode = {
                                    'i',
                                    'n',
                                },
                            },
                            ['<C-d>'] = {
                                'bufdelete',
                                mode = {
                                    'i',
                                    'n',
                                },
                            },
                        },
                    },
                },
            },
        },
    },
    {
        'so1ve/snacks-fff.nvim',
        dependencies = {
            'folke/snacks.nvim',
            {
                'dmtrKovalenko/fff.nvim',
                build = function() require('fff.download').download_or_build_binary() end,
            },
        },
    },
    {
        'pablopunk/pi.nvim',
        config = function()
            require('pi').setup({
                provider = 'opencode',
                model = 'big-pickle',
            })
        end,
    },
    {
        'folke/todo-comments.nvim',
        event = 'VeryLazy',
        ft = {
            'markdown',
            'lua',
            'typescript',
            'javascript',
        },
        dependencies = {
            'nvim-lua/plenary.nvim',
        },
        opts = {
            signs = true,
            keywords = {
                NOTE = {
                    icon = ' ',
                    color = 'hint',
                    alt = {
                        'todo',
                    },
                },
            },
        },
    },
    {
        'folke/ts-comments.nvim',
        event = 'VeryLazy',
        opts = {
            lang = {
                tsx = {
                    jsx_self_closing_element = '{/* %s */}',
                },
            },
        },
        enabled = vim.fn.has('nvim-0.10.0') == 1,
    },
    {
        'hat0uma/csvview.nvim',
        ft = {
            'csv',
            'tsv',
            'csv_semicolon',
            'csv_whitespace',
            'csv_pipe',
            'rfc_csv',
            'rfc_semicolon',
        },
        config = function()
            require('csvview').setup({
                view = {
                    display_mode = 'border',
                },
            })
            vim.cmd(' CsvViewEnable ')
        end,
    },
    {
        'iamyoki/buffer-reopen.nvim',
        opts = {},
    },
    {
        'kevinhwang91/nvim-ufo',
        event = 'BufRead',
        dependencies = {
            'kevinhwang91/promise-async',
        },
        config = function()
            local function handler(virtText, lnum, endLnum, width, truncate)
                local newVirtText = {}
                local suffix = (' 󰁂 %d '):format(endLnum - lnum)
                local sufWidth = vim.fn.strdisplaywidth(suffix)
                local targetWidth = width - sufWidth
                local curWidth = 0

                for _, chunk in ipairs(virtText) do
                    local chunkText = chunk[1]
                    local chunkWidth = vim.fn.strdisplaywidth(chunkText)

                    if targetWidth > curWidth + chunkWidth then
                        table.insert(newVirtText, chunk)
                    else
                        chunkText = truncate(chunkText, targetWidth - curWidth)

                        local hlGroup = chunk[2]

                        table.insert(newVirtText, {
                            chunkText,
                            hlGroup,
                        })

                        chunkWidth = vim.fn.strdisplaywidth(chunkText)

                        if targetWidth > curWidth + chunkWidth then
                            suffix = suffix .. (' '):rep(targetWidth - curWidth - chunkWidth)
                        end

                        break
                    end

                    curWidth = curWidth + chunkWidth
                end

                table.insert(newVirtText, {
                    suffix,
                    'MoreMsg',
                })

                return newVirtText
            end

            require('ufo').setup({
                fold_virt_text_handler = handler,
            })
        end,
    },
    {
        'kosayoda/nvim-lightbulb',
        config = function()
            require('nvim-lightbulb').setup({
                sign = {
                    enabled = false,
                },
                status_text = {
                    text_unavailable = '',
                    enabled = true,
                    text = '󱐋',
                },
                autocmd = {
                    enabled = true,
                },
            })
        end,
    },
    {
        'linrongbin16/lsp-progress.nvim',
        event = 'LspAttach',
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
            format = function(messages)
                if #messages > 0 then
                    return table.concat(messages)
                else
                    return ''
                end
            end,
        },
    },
    {
        'mg979/vim-visual-multi',
        branch = 'master',
        event = 'VeryLazy',
    },
    {
        'mrjones2014/smart-splits.nvim',
        opts = {},
    },
    {
        'nvim-tree/nvim-web-devicons',
        opts = {},
    },
    {
        'OXY2DEV/markview.nvim',
        enabled = true,
        filetype = {
            'markdown',
            'markdown_inline',
            'Avante',
            'codecompanion',
        },
        config = function()
            local function heading(level)
                return {
                    padding_left = ' ',
                    sign = '',
                    style = 'label',
                    padding_right = ' ',
                    sign_hl = 'MarkviewHeading' .. level .. 'Sign',
                    icon = string.rep('#', level) .. ' ',
                    hl = 'MarkviewHeading' .. level,
                }
            end

            local glow = {
                enable = true,
                shift_width = 0,
            }

            for i = 1, 6 do
                glow['heading_' .. i] = heading(i)
            end

            local hr = {
                thin = {
                    enable = true,
                    parts = {
                        {
                            type = 'repeating',
                            hl = 'Comment',
                            text = '─',
                            repeat_amount = function() return vim.o.columns end,
                        },
                    },
                },
            }

            require('markview').setup({
                experimental = {
                    check_rtp = false,
                    check_rtp_message = false,
                },
                markdown = {
                    code_blocks = {
                        sign = false,
                    },
                    horizontal_rules = hr.thin,
                    headings = glow,
                },
            })
        end,
    },
    {
        'gunasekar/markview-smart-tables.nvim',
        dependencies = {
            'OXY2DEV/markview.nvim',
        },
        opts = {
            wrap_minwidth = 5,
            wrap_width = 0.9,
        },
    },
    {
        'rachartier/tiny-inline-diagnostic.nvim',
        priority = 1000,
        event = 'VimEnter',
        config = function()
            require('tiny-inline-diagnostic').setup({
                preset = 'modern',
                transparent_cursorline = true,
                transparent_bg = false,
                options = {
                    show_all_diags_on_cursorline = true,
                    overflow = {
                        padding = 10,
                        mode = 'wrap',
                    },
                    break_line = {
                        enabled = true,
                        after = 30,
                    },
                    multilines = {
                        enabled = true,
                        always_show = true,
                    },
                    show_source = {
                        enabled = true,
                    },
                },
            })
            vim.diagnostic.config({
                virtual_text = false,
            })
        end,
    },
    {
        'saecki/crates.nvim',
        tag = 'stable',
        event = {
            'BufRead Cargo.toml',
        },
        config = function()
            require('crates').setup({})
            vim.keymap.set('n', '<leader>cr', ':Crates show_popup<CR>', {
                desc = 'Rust Crates Popup',
            })
        end,
    },
    {
        'smjonas/inc-rename.nvim',
        config = function() require('inc_rename').setup({}) end,
    },
    {
        'stevearc/oil.nvim',
        lazy = false,
        opts = {
            keymaps = {
                q = {
                    'actions.close',
                    mode = 'n',
                },
            },
            float = {
                max_height = 0.8,
                border = 'rounded',
                padding = 2,
                max_width = 0.4,
            },
        },
        dependencies = {
            'nvim-tree/nvim-web-devicons',
        },
    },
    {
        'supermaven-inc/supermaven-nvim',
        event = 'InsertEnter',
        opts = {},
    },
    {
        'TimUntersberger/neogit',
        cmd = 'Neogit',
        dependencies = {
            'sindrets/diffview.nvim',
        },
        opts = {
            kind = 'vsplit',
            signs = {
                section = {
                    '',
                    '',
                },
                item = {
                    '',
                    '',
                },
                hunk = {
                    '',
                    '',
                },
            },
            integrations = {
                snacks = true,
            },
            mappings = {
                commit_editor = {
                    ['<c-p>'] = 'PrevMessage',
                    ['<c-n>'] = 'NextMessage',
                },
            },
        },
    },
    {
        'tzachar/highlight-undo.nvim',
        event = 'VeryLazy',
        opts = {
            undo = {
                mode = 'n',
                map = 'undo',
                lhs = 'u',
                hlgroup = 'HighlightUndo',
            },
            redo = {
                mode = 'n',
                map = 'redo',
                lhs = '<C-r>',
                hlgroup = 'HighlightRedo',
            },
        },
    },
    {
        'Wansmer/treesj',
        event = 'BufRead',
        keys = {
            '<leader>m',
        },
        opts = {
            max_join_length = 20201120,
        },
    },
    {
        'arsham/listish.nvim',
        enabled = false,
        dependencies = {
            'arsham/arshlib.nvim',
            'nvim-treesitter/nvim-treesitter-textobjects',
        },
        config = {
            signs = {
                qflist = '',
            },
            extmarks = {
                qflist_text = 'Quickfix',
            },
        },
        keys = {
            '<leader>qq',
        },
        ft = {
            'qf',
        },
    },
    {
        'echasnovski/mini.indentscope',
        version = '*',
        enabled = false,
        config = function()
            require('mini.indentscope').setup({
                symbol = '|',
                draw = {
                    animation = require('mini.indentscope').gen_animation.none(),
                },
            })
        end,
    },
    {
        'folke/trouble.nvim',
        enabled = false,
        opts = {
            focus = true,
            pinned = true,
        },
    },
    {
        'lukas-reineke/indent-blankline.nvim',
        main = 'ibl',
        enabled = false,
        event = 'BufReadPre',
        opts = {
            scope = {
                enabled = false,
            },
            exclude = {
                filetypes = {
                    'text',
                    'markdown',
                    'yaml',
                },
            },
            indent = {
                char = '│',
            },
        },
    },
    {
        'mbbill/undotree',
        enabled = false,
    },
    {
        'MysticalDevil/inlay-hints.nvim',
        event = 'LspAttach',
        enabled = false,
        opts = {
            autocmd = {
                enable = false,
            },
        },
    },
    {
        'ThePrimeagen/git-worktree.nvim',
        event = 'VeryLazy',
        enabled = false,
        opts = {},
    },
}
