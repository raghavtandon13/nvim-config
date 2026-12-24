-- LSP servers (installed by Mason, started by mason-lspconfig) and completion.
-- LSP keymaps are in config/keymaps.lua.

-- Mason installs these if missing. Every Mason-installed server is started
-- automatically, including ones not listed here (see :Mason).
local servers = {
    'biome',
    'clangd',
    'gopls',
    'lua_ls',
    'marksman', -- markdown: heading/link completion, go-to-definition, rename, broken-link checks
    'postgres_lsp',
    'rust_analyzer',
    'tailwindcss',
    'tsc',
    'ty',
}

-- rust-analyzer: cap CPU use so big dependency trees (eframe/wgpu, ~400 crates)
-- don't max out every core and freeze the desktop. Defaults use all cores.
vim.lsp.config('rust_analyzer', {
    settings = {
        ['rust-analyzer'] = {
            numThreads = 4, -- main analysis threads
            cachePriming = { numThreads = 2 }, -- startup indexing (main freeze cause)
            check = { extraArgs = { '--jobs', '4' } }, -- cargo check on save: 4 cores, not 8
            cargo = { targetDir = true }, -- own build dir (target/rust-analyzer), no lock fights with `cargo run`
        },
    },
})

return {
    {
        'williamboman/mason-lspconfig.nvim',
        event = 'VeryLazy',
        dependencies = {
            { 'williamboman/mason.nvim', opts = { ui = { height = 0.8, border = 'single' } } },
            'neovim/nvim-lspconfig',
        },
        opts = {
            ensure_installed = servers,
            -- ts_ls (typescript-language-server) is still installed but must not start:
            -- `tsc` (TypeScript 7, native) covers TS/JS, and both together duplicate every item.
            automatic_enable = { exclude = { 'ts_ls' } },
        },
    },

    {
        'r4ppz/lspeek.nvim',
        opts = {
            select_first = false,
            stack_limit = 5,
            window = { width = 70, height = 15, border = 'single' },
            keymaps = { enter = '<CR>', close = 'q', split = 's', vsplit = 'v', tab = 't' },
        },
        keys = {
            { 'gT', function() require('lspeek').peek_type_definition() end, desc = 'Peek type definition' },
        },
    },

    {
        'folke/lazydev.nvim', -- Neovim API types for lua_ls
        ft = 'lua',
        opts = {
            library = {
                { path = '${3rd}/luv/library', words = { 'vim%.uv' } },
                { path = 'snacks.nvim', words = { 'Snacks' } },
            },
        },
    },

    {
        'saghen/blink.cmp',
        version = '1.*', -- release tags ship the prebuilt fuzzy matcher
        event = 'InsertEnter',
        dependencies = { { 'onsails/lspkind-nvim', opts = { symbol_map = { Color = '󰝤' } } } },
        config = function()
            require('blink.cmp').setup({
                -- The same keys nvim-cmp's insert preset had
                keymap = {
                    preset = 'none',
                    ['<C-n>'] = { 'select_next', 'show', 'fallback_to_mappings' },
                    ['<C-p>'] = { 'select_prev', 'show', 'fallback_to_mappings' },
                    ['<Down>'] = { 'select_next', 'fallback' },
                    ['<Up>'] = { 'select_prev', 'fallback' },
                    ['<C-y>'] = { 'accept', 'fallback' },
                    ['<C-e>'] = { 'cancel', 'fallback' },
                    ['<CR>'] = { 'accept', 'fallback' },
                    ['<C-b>'] = { 'scroll_documentation_up', 'fallback' },
                    ['<C-f>'] = { 'scroll_documentation_down', 'fallback' },
                    ['<C-i>'] = { 'show', 'fallback' },
                },
                appearance = { kind_icons = require('lspkind').symbol_map },
                completion = {
                    keyword = { range = 'full' }, -- accept replaces the whole word
                    accept = { auto_brackets = { enabled = false } },
                    list = { selection = { preselect = true, auto_insert = true } },
                    menu = {
                        border = 'rounded',
                        draw = {
                            columns = { { 'label', 'label_description', gap = 1 }, { 'kind_icon', 'kind', gap = 1 } },
                        },
                    },
                    documentation = { auto_show = true, auto_show_delay_ms = 0, window = { border = 'rounded' } },
                },
                cmdline = { enabled = false },
                sources = {
                    -- A buffer can pick its own list (todo.md, :Sheet queries)
                    default = function() return vim.b.completion_sources or { 'lsp', 'path' } end,
                    providers = {
                        lsp = { fallbacks = {} },
                        todo_dates = { name = 'Date', module = 'config.todo' },
                        sheet = { name = 'Sheet', module = 'config.sheet_complete' },
                    },
                },
            })
        end,
    },
}
