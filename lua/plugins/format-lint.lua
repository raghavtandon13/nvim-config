-- Formatting (conform, <leader>cf) and linting (nvim-lint, <leader>cl).
return {
    {
        'stevearc/conform.nvim',
        event = 'VeryLazy',
        keys = {
            {
                '<leader>cf',
                function() require('conform').format({ timeout_ms = 2000, lsp_format = 'fallback' }) end,
                desc = 'Format file',
            },
        },
        opts = {
            notify_on_error = false,
            formatters_by_ft = {
                c = { 'clang-format' },
                cpp = { 'clang-format' },
                go = { 'gofmt' },
                lua = { 'stylua' },
                python = { 'ruff_format' },
                rust = { 'rustfmt' },
                sql = { 'pg_format' },
                fish = { 'fish_indent' },
                sh = { 'shfmt' },
                bash = { 'shfmt' },
                -- JS family: biome
                html = { 'biome' },
                javascript = { 'biome' },
                javascriptreact = { 'biome' },
                json = { 'biome' },
                jsonc = { 'biome' },
                typescript = { 'biome' },
                typescriptreact = { 'biome' },
                -- Everything biome can't do: prettierd
                css = { 'prettierd' },
                markdown = { 'tablewrap' }, -- prettier flattens wrapped tables, so not prettierd
                prisma = { 'prettierd' },
                terraform = { 'prettierd' },
                yaml = { 'prettierd' },
            },
            -- Only markdown formats on save: it just re-wraps tables to the window
            format_on_save = function(buf)
                if vim.bo[buf].filetype == 'markdown' then return { timeout_ms = 5000 } end
            end,
            formatters = {
                tablewrap = {
                    format = function(_, ctx, lines, callback)
                        local tw = require('config.tablewrap')
                        callback(nil, tw.format_markdown(lines, tw.width(ctx.buf), ctx.filename))
                    end,
                },
                biome = {
                    -- Outside a biome project, fall back to ~/.config/biome
                    args = function(self, ctx)
                        local args = { 'format', '--stdin-file-path', '$FILENAME' }
                        if not self:cwd(ctx) then
                            vim.list_extend(args, { '--config-path', vim.fn.expand('~/.config/biome') })
                        end
                        return args
                    end,
                },
            },
        },
    },

    {
        'mfussenegger/nvim-lint',
        keys = {
            { '<leader>cl', function() require('lint').try_lint() end, desc = 'Lint file' },
        },
        config = function()
            require('lint').linters_by_ft = {
                markdown = { 'vale' },
                javascript = { 'eslint_d' },
                javascriptreact = { 'eslint_d' },
                typescript = { 'eslint_d' },
                typescriptreact = { 'eslint_d' },
            }
        end,
    },
}
