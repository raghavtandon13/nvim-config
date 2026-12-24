-- SQL workspace for CSV and Excel files through DuckDB. The source file is never written.
--
-- :Sheet [file] [sheet-name]   open the saved query file for a .csv/.tsv/.xlsx file
--
-- In the query file (the data is the table `data`):
--   <CR>          run the paragraph under the cursor (visual: the selection)
--   <leader>Se    export that query's full result to a new .csv or .xlsx
--   <leader>Sr    show / hide the results pane (csv-table), above the query
local M = {}

local dir = vim.fn.stdpath('data') .. '/sheet'
local results = {} -- query buf -> { buf, file }

local function fail(msg) vim.notify('Sheet: ' .. msg, vim.log.levels.ERROR) end
local function str(s) return "'" .. s:gsub("'", "''") .. "'" end

local function duckdb(sql, ...)
    local res = vim.system({ 'duckdb', '-bail', ..., '-c', sql }, { text = true }):wait()
    if res.code ~= 0 then return nil, vim.trim(res.stderr) end
    return res.stdout
end

local function is_xlsx(path) return path:lower():match('%.xlsx$') ~= nil end

local function reader(path, sheet)
    if not is_xlsx(path) then return ('read_csv_auto(%s)'):format(str(path)) end
    return ('read_xlsx(%s%s)'):format(str(path), sheet and (', sheet=' .. str(sheet)) or '')
end

-- Excel stores every number as a decimal, so phones read as 9876543210.0.
-- Columns holding only whole numbers are turned back into integers.
local function view_sql(path, sheet)
    local from = reader(path, sheet)
    if not is_xlsx(path) then return 'CREATE TEMP VIEW data AS SELECT * FROM ' .. from .. ';' end
    local load = 'LOAD excel; '
    local out, err = duckdb(load .. 'DESCRIBE SELECT * FROM ' .. from, '-json')
    if not out then return nil, err end
    local checks, names = {}, {}
    for _, c in ipairs(vim.json.decode(out)) do
        if c.column_type == 'DOUBLE' then
            local id = '"' .. c.column_name:gsub('"', '""') .. '"'
            names[#names + 1] = id
            checks[#checks + 1] = ('coalesce(bool_and(%s = trunc(%s) AND abs(%s) < 1e15), false) AS c%d'):format(id, id, id, #names)
        end
    end
    local casts = {}
    if #names > 0 then
        out, err = duckdb(load .. 'SELECT ' .. table.concat(checks, ', ') .. ' FROM ' .. from, '-json')
        if not out then return nil, err end
        local row = vim.json.decode(out)[1]
        for i, id in ipairs(names) do
            local whole = row['c' .. i]
            if whole == true or whole == 'true' then casts[#casts + 1] = ('CAST(%s AS BIGINT) AS %s'):format(id, id) end
        end
    end
    local cols = #casts > 0 and ('* REPLACE (' .. table.concat(casts, ', ') .. ')') or '*'
    return ('%sCREATE TEMP VIEW data AS SELECT %s FROM %s;'):format(load, cols, from)
end

-- Run one query and write its whole result to `out` (.csv or .xlsx).
function M.write(path, sheet, query, out)
    query = vim.trim(query):gsub('[;%s]+$', '')
    if query == '' then return nil, 'no query here' end
    local view, err = view_sql(path, sheet)
    if not view then return nil, err end
    local fmt = 'FORMAT csv, HEADER true'
    if is_xlsx(out) then
        view, fmt = 'LOAD excel; ' .. view, 'FORMAT xlsx, HEADER true'
    end
    local ok
    ok, err = duckdb(('%s\nCOPY (\n%s\n) TO %s (%s);'):format(view, query, str(out), fmt))
    return ok and true, err
end

local badges = {} -- results window -> floating row count

local function close_badge(win)
    if badges[win] and vim.api.nvim_win_is_valid(badges[win]) then vim.api.nvim_win_close(badges[win], true) end
    badges[win] = nil
end

-- Row count of the query result, floating in the pane's top-right corner.
local function badge(win, file)
    close_badge(win)
    local res = vim.system({ 'xan', 'count', file }, { text = true }):wait()
    if res.code ~= 0 then return end
    local text = ' ' .. vim.trim(res.stdout) .. ' rows '
    local buf = vim.api.nvim_create_buf(false, true)
    vim.bo[buf].bufhidden = 'wipe'
    vim.api.nvim_buf_set_lines(buf, 0, -1, false, { text })
    local function place()
        return { relative = 'win', win = win, anchor = 'NE', row = 0, col = vim.api.nvim_win_get_width(win), width = #text, height = 1 }
    end
    local float = vim.api.nvim_open_win(buf, false, vim.tbl_extend('force', place(), { style = 'minimal', border = 'rounded', focusable = false }))
    vim.wo[float].winhighlight = 'NormalFloat:CsvHeader,FloatBorder:CsvBorder'
    badges[win] = float
    local group = vim.api.nvim_create_augroup('sheet_badge_' .. win, { clear = true })
    vim.api.nvim_create_autocmd('WinResized', {
        group = group,
        callback = function()
            if vim.api.nvim_win_is_valid(float) and vim.api.nvim_win_is_valid(win) then vim.api.nvim_win_set_config(float, place()) end
        end,
    })
    vim.api.nvim_create_autocmd('WinClosed', {
        group = group,
        pattern = tostring(win),
        callback = function() vim.schedule(function() close_badge(win) end) end,
    })
end

local function show(qbuf, file)
    local r = results[qbuf] or {}
    local from = vim.api.nvim_get_current_win()
    local win = r.buf and vim.api.nvim_buf_is_valid(r.buf) and vim.fn.bufwinid(r.buf) or -1
    if win == -1 then
        -- results above, query below
        vim.cmd('aboveleft split')
        vim.wo.winbar = ''
        vim.api.nvim_win_set_height(from, math.max(8, math.floor(vim.o.lines * 0.35)))
    else
        vim.api.nvim_set_current_win(win)
    end
    local old = r.buf
    vim.cmd('CsvTable ' .. vim.fn.fnameescape(file))
    results[qbuf] = { buf = vim.api.nvim_get_current_buf(), file = file }
    -- divider in the table's border colour
    for _, w in ipairs({ vim.api.nvim_get_current_win(), from }) do
        vim.wo[w][0].winhighlight = 'WinSeparator:CsvBorder'
    end
    badge(vim.api.nvim_get_current_win(), file)
    vim.api.nvim_set_current_win(from)
    if old and old ~= results[qbuf].buf and vim.api.nvim_buf_is_valid(old) then
        vim.api.nvim_buf_delete(old, { force = true })
    end
end

function M.run(qbuf, query)
    local out = vim.fn.tempname() .. '.csv'
    -- shortcut: blocks the editor while DuckDB runs; make async if large files feel stuck.
    local ok, err = M.write(vim.b[qbuf].sheet_file, vim.b[qbuf].sheet_name, query, out)
    if not ok then return fail(err) end
    show(qbuf, out)
end

function M.export(qbuf, query, out)
    out = vim.fn.fnamemodify(vim.fn.expand(out), ':p')
    if not (out:lower():match('%.csv$') or is_xlsx(out)) then return fail('export name must end in .csv or .xlsx') end
    if vim.uv.fs_lstat(out) then return fail(out .. ' already exists') end
    local ok, err = M.write(vim.b[qbuf].sheet_file, vim.b[qbuf].sheet_name, query, out)
    if not ok then return fail(err) end
    vim.notify('Sheet: saved ' .. out)
end

local function paragraph()
    local row = vim.api.nvim_win_get_cursor(0)[1]
    local lines = vim.api.nvim_buf_get_lines(0, 0, -1, false)
    if vim.trim(lines[row] or '') == '' then return '' end
    local s, e = row, row
    while s > 1 and vim.trim(lines[s - 1]) ~= '' do
        s = s - 1
    end
    while e < #lines and vim.trim(lines[e + 1]) ~= '' do
        e = e + 1
    end
    return table.concat(vim.list_slice(lines, s, e), '\n')
end

local function selection()
    local lines = vim.fn.getregion(vim.fn.getpos('v'), vim.fn.getpos('.'), { type = vim.fn.mode() })
    vim.api.nvim_feedkeys(vim.keycode('<Esc>'), 'nx', false)
    return table.concat(lines, '\n')
end

local function attach(buf)
    local head = vim.api.nvim_buf_get_lines(buf, 0, 3, false)
    local path, sheet
    for _, l in ipairs(head) do
        path = path or l:match('^%-%- source: (.+)$')
        sheet = sheet or l:match('^%-%- sheet: (.+)$')
    end
    if not path then return end
    vim.b[buf].sheet_file, vim.b[buf].sheet_name = path, sheet
    -- column completion (config/sheet_complete.lua)
    vim.b[buf].sheet_from = reader(path, sheet)
    vim.b[buf].completion_sources = { 'sheet' }

    local function map(mode, lhs, fn, desc) vim.keymap.set(mode, lhs, fn, { buffer = buf, desc = desc }) end
    local function export(query)
        local default = (path:gsub('%.%w+$', '')) .. '-export.csv'
        vim.ui.input({ prompt = 'Export to (.csv/.xlsx): ', default = default, completion = 'file' }, function(out)
            if out and out ~= '' then M.export(buf, query, out) end
        end)
    end
    map('n', '<CR>', function() M.run(buf, paragraph()) end, 'Sheet: run paragraph')
    map('x', '<CR>', function() M.run(buf, selection()) end, 'Sheet: run selection')
    map('n', '<leader>Se', function() export(paragraph()) end, 'Sheet: export result')
    map('x', '<leader>Se', function() export(selection()) end, 'Sheet: export selection')
    map('n', '<leader>Sr', function()
        local r = results[buf]
        if not r then return fail('run a query first') end
        local win = vim.api.nvim_buf_is_valid(r.buf) and vim.fn.bufwinid(r.buf) or -1
        if win ~= -1 then
            vim.api.nvim_win_close(win, false)
        else
            show(buf, r.file)
        end
    end, 'Sheet: toggle results')
end

function M.open(file, sheet)
    file = file and file ~= '' and vim.fn.expand(file) or vim.api.nvim_buf_get_name(0)
    file = vim.fn.fnamemodify(file, ':p')
    local ext = (file:match('%.(%w+)$') or ''):lower()
    if not vim.uv.fs_stat(file) or not ({ csv = true, tsv = true, xlsx = true })[ext] then
        return fail('give me a .csv, .tsv or .xlsx file')
    end
    vim.fn.mkdir(dir, 'p')
    local key = vim.fn.sha256(file .. '\0' .. (sheet or '')):sub(1, 8)
    local query_file = ('%s/%s.%s.sql'):format(dir, vim.fs.basename(file), key)
    if not vim.uv.fs_stat(query_file) then
        local lines = { '-- source: ' .. file }
        if sheet then lines[#lines + 1] = '-- sheet: ' .. sheet end
        vim.list_extend(lines, { '', 'SELECT * FROM data;' })
        vim.fn.writefile(lines, query_file)
    end
    vim.cmd.edit(vim.fn.fnameescape(query_file))
    M.run(vim.api.nvim_get_current_buf(), 'SELECT * FROM data') -- preview on open
end

function M.setup()
    vim.api.nvim_create_user_command('Sheet', function(o) M.open(o.fargs[1], o.fargs[2] and table.concat(o.fargs, ' ', 2)) end, {
        nargs = '*',
        complete = 'file',
        desc = 'SQL on a CSV or Excel file',
    })
    vim.api.nvim_create_autocmd({ 'BufReadPost', 'BufNewFile' }, {
        pattern = dir .. '/*.sql',
        group = vim.api.nvim_create_augroup('sheet_query', { clear = true }),
        callback = function(ev) attach(ev.buf) end,
    })
end

return M
