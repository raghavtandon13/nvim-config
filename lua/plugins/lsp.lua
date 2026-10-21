-- LSP servers (installed by Mason, started by mason-lspconfig) and completion.
-- LSP keymaps are in config/keymaps.lua.

-- Mason installs these if missing. Every Mason-installed server is started
-- automatically, including ones not listed here (see :Mason).
local servers = {
    'biome',
    'clangd',
    'gopls',
    'lua_ls',
    'postgres_lsp',
    'rust_analyzer',
    'tailwindcss',
    'tsc',
    'ty',
}

return {
    {
        'williamboman/mason-lspconfig.nvim',
        event = 'VeryLazy',
        dependencies = {
            { 'williamboman/mason.nvim', opts = { ui = { height = 0.8, border = 'single' } } },
            'neovim/nvim-lspconfig',
        },
        opts = { ensure_installed = servers },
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
        opts = { library = { { path = '${3rd}/luv/library', words = { 'vim%.uv' } } } },
    },

    {
        'hrsh7th/nvim-cmp',
        event = 'InsertEnter',
        dependencies = {
            'hrsh7th/cmp-nvim-lsp',
            'hrsh7th/cmp-path',
            { 'onsails/lspkind-nvim', opts = { symbol_map = { Supermaven = '', Color = '󰝤' } } },
        },
        config = function()
            local cmp = require('cmp')
            cmp.setup({
                completion = { completeopt = 'menu,menuone,noinsert' },
                window = {
                    completion = { border = 'rounded' },
                    documentation = { border = 'rounded' },
                },
                formatting = { format = require('lspkind').cmp_format() },
                mapping = cmp.mapping.preset.insert({
                    ['<C-b>'] = cmp.mapping.scroll_docs(-4),
                    ['<C-f>'] = cmp.mapping.scroll_docs(4),
                    ['<C-i>'] = cmp.mapping.complete(),
                    ['<CR>'] = cmp.mapping.confirm({ select = true, behavior = cmp.ConfirmBehavior.Replace }),
                }),
                sources = { { name = 'nvim_lsp' }, { name = 'path' } },
            })
        end,
    },
}
