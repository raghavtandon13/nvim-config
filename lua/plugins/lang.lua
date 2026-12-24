-- Filetype tools: markdown, CSV, Rust crates, LeetCode.
local csv_filetypes = { 'csv', 'tsv', 'csv_semicolon', 'csv_whitespace', 'csv_pipe', 'rfc_csv', 'rfc_semicolon' }

return {
    --[[ Markdown: markview renders in the buffer, md-pdf prints a clean PDF. (:ToPdf in config/tohtmlpdf.lua
         prints any buffer as it looks on screen.) ]]
    {
        'OXY2DEV/markview.nvim',
        lazy = false, -- markview lazy-loads itself; its README says not to lazy-load it
        config = function()
            local headings = { enable = true, shift_width = 0 }
            for level = 1, 6 do
                headings['heading_' .. level] = {
                    style = 'label',
                    icon = string.rep('#', level) .. ' ',
                    sign = '',
                    padding_left = ' ',
                    padding_right = ' ',
                    hl = 'MarkviewHeading' .. level,
                    sign_hl = 'MarkviewHeading' .. level .. 'Sign',
                }
            end

            require('markview').setup({
                experimental = { check_rtp = false, check_rtp_message = false },
                markdown = {
                    -- Tables stay plain text; :TableWrap (config/commands.lua) wraps them in the file itself
                    tables = { enable = false },
                    -- Keep the real indent so 'breakindent' lines wrapped text up under the item (options.lua).
                    -- markview's own wrap indent is skipped inside treesitter folds and guesses break points.
                    list_items = {
                        wrap = false,
                        marker_minus = { add_padding = false },
                        marker_plus = { add_padding = false },
                        marker_star = { add_padding = false },
                        marker_dot = { add_padding = false },
                        marker_parenthesis = { add_padding = false },
                    },
                    code_blocks = { sign = false },
                    headings = headings,
                    horizontal_rules = {
                        enable = true,
                        parts = {
                            {
                                type = 'repeating',
                                text = '─',
                                hl = 'Comment',
                                repeat_amount = function() return vim.o.columns end,
                            },
                        },
                    },
                },
            })
        end,
    },
    {
        'arminveres/md-pdf.nvim',
        branch = 'main',
        keys = {
            {
                '<leader>cP',
                function() require('md-pdf').convert_md_to_pdf() end,
                ft = 'markdown',
                desc = 'Markdown to PDF',
            },
            {
                '<leader>cp',
                function()
                    -- output_path must be relative to the file's dir, so climb to / then go into /tmp
                    local depth = #vim.split(vim.fn.expand('%:p:h'), '/', { trimempty = true })
                    local cfg = require('md-pdf.config').options
                    local saved = cfg.output_path
                    cfg.output_path = string.rep('../', depth) .. 'tmp/md-pdf'
                    require('md-pdf').convert_md_to_pdf()
                    cfg.output_path = saved -- the plugin reads it synchronously, so restoring now is safe
                end,
                ft = 'markdown',
                desc = 'Markdown to PDF (temp preview in /tmp)',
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
                '--from=markdown+mark', -- so ==highlight== prints highlighted, as in the editor
            },
        },
    },

    --[[ CSV: csvview aligns and colours columns ]]
    {
        'hat0uma/csvview.nvim',
        ft = csv_filetypes,
        config = function()
            require('csvview').setup({ view = { display_mode = 'border' } })
            vim.cmd('CsvViewEnable')
        end,
    },

    --[[ Rust ]]
    {
        'saecki/crates.nvim',
        tag = 'stable',
        event = { 'BufRead Cargo.toml' },
        opts = {},
        keys = {
            { '<leader>cr', '<cmd>Crates show_popup<CR>', ft = 'toml', desc = 'Crate info' },
        },
    },

    --[[ LeetCode ]]
    {
        'kawre/leetcode.nvim',
        -- `nvim leetcode.nvim` opens it; otherwise wait for :Leet
        lazy = vim.fn.argv(0, -1) ~= 'leetcode.nvim',
        cmd = 'Leet',
        dependencies = { 'nvim-lua/plenary.nvim', 'MunifTanjim/nui.nvim' },
        opts = { storage = { home = '~/Code/crap/lc' } },
    },
}
