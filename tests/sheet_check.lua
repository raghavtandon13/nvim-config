-- Run: nvim --headless -c 'luafile tests/sheet_check.lua'
local ok, err = pcall(function()
    local sheet = require('config.sheet')
    local d = vim.fn.tempname()
    vim.fn.mkdir(d, 'p')
    local csv = d .. '/in put.csv'
    local original = { 'phone,state,salary', '9876543210,Delhi,30000', '9876500000,Bihar,' }
    vim.fn.writefile(original, csv)

    sheet.open(csv)
    local q = vim.api.nvim_get_current_buf()
    assert(vim.b[q].sheet_file == csv, 'query file not attached')
    sheet.run(q, 'SELECT * FROM data; ')
    vim.wait(3000)
    local shown
    for _, w in ipairs(vim.api.nvim_list_wins()) do
        local b = vim.api.nvim_win_get_buf(w)
        if vim.bo[b].filetype == 'csv-table' then shown = table.concat(vim.api.nvim_buf_get_lines(b, 0, -1, false), '\n') end
    end
    assert(shown and shown:find('Bihar'), 'results table missing')
    assert(vim.api.nvim_get_current_buf() == q, 'focus left the query file')

    local xlsx = d .. '/out.xlsx'
    sheet.export(q, 'SELECT * FROM data', xlsx)
    local back = d .. '/back.csv'
    assert(sheet.write(xlsx, nil, 'SELECT * FROM data', back))
    local lines = vim.fn.readfile(back)
    assert(lines[2] == '9876543210,Delhi,30000', 'xlsx round trip changed values: ' .. lines[2])

    sheet.export(q, 'SELECT 1', back) -- must refuse
    assert(#vim.fn.readfile(back) == 3, 'overwrote an existing file')
    assert(not sheet.write(csv, nil, 'SELEC nope', d .. '/bad.csv'), 'bad SQL reported success')
    assert(vim.deep_equal(vim.fn.readfile(csv), original), 'source file changed')

    sheet.run(q, 'SELECT * FROM data WHERE false')
    vim.wait(2000)
    vim.fn.delete(vim.api.nvim_buf_get_name(q))
end)
io.stdout:write(ok and 'sheet check OK\n' or ('FAIL: ' .. err .. '\n'))
vim.cmd(ok and 'qa!' or 'cq')
