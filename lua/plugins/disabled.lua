-- Replaced plugins, kept in case we go back. To restore one: remove its
-- `enabled = false`, move it back to its old file and drop the replacement.
-- Full pre-swap copy of the config: ~/Code/crap/nvim-before-plugin-swap
return {
    -- Replaced by blink.cmp (plugins/lsp.lua); config/todo.lua and
    -- config/sheet_complete.lua now use blink's source API
    {
        'hrsh7th/nvim-cmp',
        enabled = false,
        event = 'InsertEnter',
        dependencies = {
            'hrsh7th/cmp-nvim-lsp',
            'hrsh7th/cmp-path',
            { 'onsails/lspkind-nvim', opts = { symbol_map = { Color = '󰝤' } } },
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

    -- Replaced by built-in folding (config/options.lua, config/autocmds.lua)
    {
        'kevinhwang91/nvim-ufo',
        enabled = false,
        event = 'BufRead',
        dependencies = { 'kevinhwang91/promise-async' },
        keys = {
            { 'zM', function() require('ufo').closeAllFolds() end, desc = 'Close all folds' },
            { 'zR', function() require('ufo').openAllFolds() end, desc = 'Open all folds' },
        },
        opts = {
            -- Folded line shows its text, then " 󰁂 <n> " for the hidden line count
            fold_virt_text_handler = function(virt_text, lnum, end_lnum, width, truncate)
                local result = {}
                local suffix = (' 󰁂 %d '):format(end_lnum - lnum)
                local target_width = width - vim.fn.strdisplaywidth(suffix)
                local cur_width = 0
                for _, chunk in ipairs(virt_text) do
                    local text = chunk[1]
                    local chunk_width = vim.fn.strdisplaywidth(text)
                    if target_width > cur_width + chunk_width then
                        table.insert(result, chunk)
                    else
                        text = truncate(text, target_width - cur_width)
                        table.insert(result, { text, chunk[2] })
                        chunk_width = vim.fn.strdisplaywidth(text)
                        if cur_width + chunk_width < target_width then
                            suffix = suffix .. (' '):rep(target_width - cur_width - chunk_width)
                        end
                        break
                    end
                    cur_width = cur_width + chunk_width
                end
                table.insert(result, { suffix, 'MoreMsg' })
                return result
            end,
        },
    },

    -- Replaced by multicursor.nvim (plugins/editor.lua)
    { 'mg979/vim-visual-multi', branch = 'master', event = 'VeryLazy', enabled = false },

    -- Replaced by the lsp_progress component (plugins/ui.lua)
    {
        'linrongbin16/lsp-progress.nvim',
        enabled = false,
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
}
