-- Filetype tools: markdown, CSV, Rust crates, LeetCode.
local csv_filetypes = { 'csv', 'tsv', 'csv_semicolon', 'csv_whitespace', 'csv_pipe', 'rfc_csv', 'rfc_semicolon' }

return {
    --[[ Markdown: markview renders in the buffer, markdown-preview in the
         browser, md-pdf prints a clean PDF. (:ToPdf in config/tohtmlpdf.lua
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
        'iamcco/markdown-preview.nvim',
        build = 'cd app && yarn install',
        cmd = { 'MarkdownPreviewToggle', 'MarkdownPreview', 'MarkdownPreviewStop' },
        ft = { 'markdown' },
        init = function() vim.g.mkdp_filetypes = { 'markdown' } end,
    },
    {
        'arminveres/md-pdf.nvim',
        branch = 'main',
        keys = {
            {
                '<leader>cp',
                function() require('md-pdf').convert_md_to_pdf() end,
                ft = 'markdown',
                desc = 'Markdown to PDF',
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

    --[[ CSV: csvview aligns columns, rainbow_csv colours them ]]
    {
        'hat0uma/csvview.nvim',
        ft = csv_filetypes,
        config = function()
            require('csvview').setup({ view = { display_mode = 'border' } })
            vim.cmd('CsvViewEnable')
        end,
    },
    {
        'cameron-wags/rainbow_csv.nvim',
        config = true,
        ft = csv_filetypes,
        cmd = { 'RainbowDelim', 'RainbowDelimSimple', 'RainbowDelimQuoted', 'RainbowMultiDelim' },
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
