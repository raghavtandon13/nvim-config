return {
    {
        'stevearc/conform.nvim',
        event = 'VeryLazy',
        config = function()
            require('conform').setup({
                notify_on_error = false,
                formatters_by_ft = {
                    c = {
                        'clang-format',
                    },
                    cpp = {
                        'clang-format',
                    },
                    css = {
                        'prettierd',
                    },
                    go = {
                        'gofmt',
                    },
                    html = {
                        'biome',
                    },
                    javascript = {
                        'biome',
                    },
                    javascriptreact = {
                        'biome',
                    },
                    json = {
                        'biome',
                    },
                    jsonc = {
                        'biome',
                    },
                    lua = {
                        'stylua',
                    },
                    markdown = {
                        'prettierd',
                    },
                    prisma = {
                        'prettierd',
                    },
                    python = {
                        'ruff_format',
                    },
                    rust = {
                        'rustfmt',
                    },
                    terraform = {
                        'prettierd',
                    },
                    typescript = {
                        'biome',
                    },
                    typescriptreact = {
                        'biome',
                    },
                    yaml = {
                        'prettierd',
                    },
                    sh = {
                        'shfmt',
                    },
                    bashrc = {
                        'shfmt',
                    },
                    sql = {
                        'pg_format',
                    },
                    fish = {
                        'fish_indent',
                    },
                },
                formatters = {
                    biome = {
                        args = function(self, ctx)
                            if self:cwd(ctx) then
                                return {
                                    'format',
                                    '--stdin-file-path',
                                    '$FILENAME',
                                }
                            end

                            return {
                                'format',
                                '--stdin-file-path',
                                '$FILENAME',
                                '--config-path',
                                vim.fn.expand('~/.config/biome'),
                            }
                        end,
                    },
                },
            })
            vim.keymap.set(
                'n',
                '<leader>cf',
                function()
                    require('conform').format({
                        timeout_ms = 2000,
                        async = false,
                        lsp_fall = true,
                    })
                end,
                {
                    silent = true,
                    desc = 'Code Format',
                }
            )
        end,
    },
    {
        'mfussenegger/nvim-lint',
        event = 'VeryLazy',
        enabled = true,
        config = function()
            require('lint').linters_by_ft = {
                markdown = {
                    'vale',
                },
                javascript = {
                    'eslint_d',
                },
                typescript = {
                    'eslint_d',
                },
                javascriptreact = {
                    'eslint_d',
                },
                typescriptreact = {
                    'eslint_d',
                },
            }

            vim.keymap.set('n', '<leader>cl', function() require('lint').try_lint() end, {
                silent = true,
                desc = 'Code Lint',
            })
        end,
    },
}
