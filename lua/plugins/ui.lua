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
    { event = 'msg_show', find = 'Query error' },
    { event = 'msg_show', find = '^[^-]+-query-20[^-]+$' },
}

return {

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
            -- Transparent only on dark: the terminal background is dark, so a
            -- transparent light theme would show dark behind light-theme text.
            vim.api.nvim_create_autocmd('ColorSchemePre', {
                group = vim.api.nvim_create_augroup('theme_transparency', { clear = true }),
                callback = function(args)
                    local name = args.match
                    local light = name == 'rose-pine-dawn'
                        or (vim.o.background == 'light' and name ~= 'rose-pine-main' and name ~= 'rose-pine-moon')
                    require('rose-pine').setup({ styles = { transparency = not light } })
                    vim.g.gruvbox_material_transparent_background = light and 0 or 1
                end,
            })
        end,
    },
    {
        -- Variants follow 'background'; colors/gruvbox-material-{dark,light}.lua
        -- set it, so both show up in :colorscheme and <leader>sc.
        'sainnhe/gruvbox-material',
        lazy = false,
        priority = 1000,
        init = function() vim.g.gruvbox_material_background = 'medium' end,
    },
    {
        'nvim-lualine/lualine.nvim',
        event = 'VeryLazy',
        -- A function, so the requires below wait until lualine actually loads
        opts = function()
            local orange = { fg = '#ff9e64' }
            -- "[server] spinner" while an LSP server reports progress
            local frames = { '●∙∙', '∙●∙', '∙∙●', '∙●∙' }
            local active, frame = {}, 0 -- active[client_id][token]
            vim.api.nvim_create_autocmd('LspProgress', {
                group = vim.api.nvim_create_augroup('lualine_lsp_progress', { clear = true }),
                callback = function(args)
                    local id, params = args.data.client_id, args.data.params
                    active[id] = active[id] or {}
                    active[id][params.token] = params.value.kind ~= 'end' or nil
                    frame = frame + 1
                    require('lualine').refresh()
                end,
            })
            local function lsp_progress()
                local out = ''
                for id, tokens in pairs(active) do
                    local client = next(tokens) and vim.lsp.get_client_by_id(id)
                    if client then out = out .. '[' .. client.name .. '] ' .. frames[frame % #frames + 1] end
                end
                return out
            end

            -- MODE | branch, AI spinner, project, selection, diagnostics, diff,
            -- code-action bulb, macro recording | search count | LSP progress | buffers
            return {
                options = {
                    component_separators = '|',
                    -- Explicit: lualine otherwise guesses from 'laststatus' at load time
                    -- and can end up drawing a statusline under every split.
                    globalstatus = true,
                    -- Rounded caps (Nerd Font glyphs as escapes so tools can't strip them)
                    -- on the outer end of every coloured block: mode, the left info
                    -- block, LSP progress and buffers. The middle stays transparent.
                    section_separators = { left = '\u{E0B4}', right = '\u{E0B6}' },
                    -- Colours from the colorscheme's own lualine theme ('auto' finds it
                    -- by name; lualine redoes this on every switch), muted: the mode's
                    -- accent becomes the text, on a faint tint of it over the editor
                    -- background, so the bubbles sit just off it instead of glowing.
                    theme = function()
                        -- Mix toward the editor background; a transparent one shows the
                        -- terminal, whose colour (from .wezterm.lua) we can't query.
                        local normal = vim.api.nvim_get_hl(0, { name = 'Normal', link = false })
                        local term = normal.bg and ('#%06x'):format(normal.bg) or '#141414'
                        local text = normal.fg and ('#%06x'):format(normal.fg) or '#c6c6c6'
                        local function tint(hex, amount)
                            if type(hex) ~= 'string' or not hex:match('^#%x%x%x%x%x%x$') then return '#2a2a2a' end
                            local out = '#'
                            for i = 2, 6, 2 do
                                local a, b = tonumber(hex:sub(i, i + 1), 16), tonumber(term:sub(i, i + 1), 16)
                                out = out .. ('%02x'):format(math.floor(a * amount + b * (1 - amount) + 0.5))
                            end
                            return out
                        end
                        local theme = require('lualine.utils.loader').load_theme('auto')
                        for _, mode in pairs(theme) do
                            local accent = mode.a and mode.a.bg
                            if accent then
                                local bubble = { fg = accent, bg = tint(accent, 0.22), gui = 'bold' }
                                local inner = { fg = text, bg = tint(accent, 0.1) }
                                mode.a, mode.z, mode.b, mode.y = bubble, bubble, inner, inner
                            end
                            if mode.c then mode.c.bg = 'NONE' end
                            if mode.x then mode.x.bg = 'NONE' end
                        end
                        return theme
                    end,
                },
                sections = {
                    lualine_a = {
                        {
                            'mode',
                            fmt = function(str) return ' ' .. str:sub(1, 1) end,
                        },
                    },
                    lualine_b = {
                        {
                            function() return 'FULLSCREEN' end,
                            cond = function() return vim.t.fullscreen == true end,
                            color = orange,
                        },
                        'branch',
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
                    lualine_y = { lsp_progress },
                    lualine_z = {
                        {
                            'buffers',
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
                progress = { enabled = false }, -- shown in the statusline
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
                { '<leader>b', group = 'Buffer' },
                { '<leader>c', group = 'Code' },
                { '<leader>d', group = 'Diagnostics' },
                { '<leader>g', group = 'Git', mode = { 'n', 'v' } },
                { '<leader>M', group = 'Mongo' },
                { '<leader>r', group = 'Rename' },
                { '<leader>s', group = 'Search' },
                { '<leader>S', group = 'Sheet' },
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
                    show_diags_only_under_cursor = true,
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
    {
        'LongYinStudio/suda.nvim',
        enabled = false,
        event = { 'BufReadPre', 'BufNewFile' },
        cmd = { 'SudaWrite', 'SudaRead', 'SudaEdit', 'SudoWrite', 'SudoRead', 'SudoEdit' },
        opts = {},
    },
}
