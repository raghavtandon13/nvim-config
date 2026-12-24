return {
    -- Spreadsheet-style read-only viewer (needs `xan`). On demand only; :Sheet uses it for results.
    {
        'cseickel/csv-table.nvim',
        cmd = 'CsvTable',
        -- Dummy extension: an empty list makes it capture every file.
        opts = { extensions = { 'nocsvtableauto' } },
    },
    {
        'necrom4/calcium.nvim',
        cmd = { 'Calcium' },
        opts = {
            notifications = true,
            default_mode = 'append',
            scratchpad = {
                border = 'rounded',
                virtual_text = { format = '= %s', highlight_group = 'Comment' },
                result_variable = 'ans',
            },
        },
        keys = { { '<leader>cc', ':Calcium<CR>', desc = 'Calculate', mode = { 'n', 'v' }, silent = true } },
    },
    { 'nvim-mini/mini.align', version = false, opts = {} },
    { 'mistricky/codesnap.nvim', tag = 'v2.0.5' },
}
