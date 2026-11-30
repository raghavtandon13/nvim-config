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
