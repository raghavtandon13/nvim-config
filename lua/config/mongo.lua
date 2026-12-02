-- Mongo explorer: a query file per connection, run with <CR>, results in a highlighted split.
--
-- :Mongo [conn]   open the query file for a connection (picker when no name given)
--
-- In a query file (<conn>.mongo.js):
--   <CR>          run the paragraph under the cursor (visual: run the selection)
--   <leader>Mc    pick a collection and insert db["name"]
--   <leader>Mr    show / hide the results split
--   <leader>Mx    restart mongosh (cancels a stuck or slow query)
--   <leader>Me    export the paragraph's (or selection's) full result to CSV or JSON
--
-- Connections mirror the fish `db` function: DB_URI_NB/CM/LS, an "s" suffix reads from
-- secondaries. Query files live in mongosh's edit folder, so the jsconfig + types there
-- give completion, and ~/.mongoshrc.js keeps the collection list current.
local M = {}

local dir = vim.fn.expand('~/.mongodb/mongosh/editor')
local types_file = dir .. '/collections.d.ts'
local END = '\30END:' -- \30 = record separator, never in normal output

-- name -> { env = 'DB_URI_..', secondary = bool } ; 'local' is the only non-prod one
local connections = {
    nb = { env = 'DB_URI_NB' },
    nbs = { env = 'DB_URI_NB', secondary = true },
    cm = { env = 'DB_URI_CM' },
    cms = { env = 'DB_URI_CM', secondary = true },
    ls = { env = 'DB_URI_LS' },
    lss = { env = 'DB_URI_LS', secondary = true },
    ['local'] = { uri = 'mongodb://localhost:27017/test', safe = true },
}
local conn_names = { 'cm', 'cms', 'nb', 'nbs', 'ls', 'lss', 'local' }

local function conn_uri(name)
    local c = connections[name]
    if not c then return nil, 'unknown connection ' .. name end
    if c.uri then return c.uri end
    local base = vim.env[c.env]
    if not base or base == '' then return nil, c.env .. ' is not set (start nvim from fish)' end
    if c.secondary then base = base .. (base:find('?', 1, true) and '&' or '?') .. 'readPreference=secondary' end
    return base
end

local function is_prod(name) return not (connections[name] and connections[name].safe) end

--[[ Sessions: one long-running mongosh per connection, fed through a pipe ]]

local sessions = {} -- name -> { job, buf_out, queue, current, db }

-- Drop carriage returns and the "| " continuation prompts mongosh echoes for multi-line input.
local function clean(out)
    local lines = {}
    for _, l in ipairs(vim.split(out:gsub('\r', ''), '\n')) do
        while l:sub(1, 2) == '| ' do
            l = l:sub(3)
        end
        table.insert(lines, l)
    end
    return vim.trim(table.concat(lines, '\n'))
end

local send_next

local function on_stdout(s, data)
    -- jobstart splits on newlines; the last item is a partial line
    s.pending = s.pending .. table.concat(data, '\n')
    while s.current do
        local marker = END .. s.current.id
        local i = s.pending:find(marker, 1, true)
        if not i then return end
        local out = s.pending:sub(1, i - 1)
        s.pending = s.pending:sub(i + #marker):gsub('^\n', '')
        local req = s.current
        s.current = nil
        vim.schedule(function() req.cb(clean(out), (vim.uv.hrtime() - req.started) / 1e6) end)
        send_next(s)
    end
end

-- __mexport(value, file, "csv"|"json"): mongosh drains the cursor and writes the file itself, so
-- big exports never pass through nvim. CSV flattens nested objects to dotted columns; arrays and
-- other BSON values go in as relaxed EJSON text, ObjectIds as hex, dates as ISO.
-- shortcut: toArray holds the whole result in mongosh's memory; stream with a cursor loop if
-- an export ever runs out of memory.
local EXPORT_JS = [[
globalThis.__mexport = function (v, file, fmt) {
  let docs = v && typeof v.toArray === "function" ? v.toArray() : v;
  if (!Array.isArray(docs)) docs = [docs];
  const fs = require("fs");
  if (fmt === "json") {
    fs.writeFileSync(file, EJSON.stringify(docs, null, 2, { relaxed: true }));
    return "exported " + docs.length + " rows to " + file;
  }
  const isDate = (x) => Object.prototype.toString.call(x) === "[object Date]";
  const isPlain = (x) => x && typeof x === "object" && !Array.isArray(x) && !isDate(x) && !x._bsontype;
  const cols = new Map(), rows = [];
  for (const d of docs) {
    const row = {};
    const walk = (o, pre) => { for (const k of Object.keys(o)) { const key = pre + k; if (isPlain(o[k])) walk(o[k], key + "."); else { row[key] = o[k]; cols.set(key, true); } } };
    isPlain(d) ? walk(d, "") : ((row.value = d), cols.set("value", true));
    rows.push(row);
  }
  const cell = (x) => {
    let t = x == null ? "" : isDate(x) ? x.toISOString() : x._bsontype === "ObjectId" ? x.toHexString()
      : typeof x === "object" ? EJSON.stringify(x, { relaxed: true }) : String(x);
    return /[",\r\n]/.test(t) ? '"' + t.replace(/"/g, '""') + '"' : t;
  };
  const head = [...cols.keys()];
  fs.writeFileSync(file, [head.map(cell).join(","), ...rows.map((r) => head.map((c) => cell(r[c])).join(","))].join("\n") + "\n");
  return "exported " + docs.length + " rows to " + file;
}]]

local function start(name)
    local uri, err = conn_uri(name)
    if not uri then return nil, err end
    local s = { name = name, queue = {}, pending = '', ids = 0 }
    s.job = vim.fn.jobstart({ 'mongosh', '--quiet', uri }, {
        on_stdout = function(_, data) on_stdout(s, data) end,
        on_stderr = function(_, data) on_stdout(s, data) end,
        on_exit = function()
            if sessions[name] == s then sessions[name] = nil end
            if s.current then
                local req = s.current
                vim.schedule(function() req.cb(clean(s.pending) .. '\n// mongosh exited', 0) end)
            end
        end,
    })
    if s.job <= 0 then return nil, 'could not start mongosh' end
    sessions[name] = s
    -- No prompt text in the output, deep documents printed in full, and up to 10,000 results
    -- per run instead of 20 + "Type it". shellBatchSize lasts for this session only;
    -- config.set would save to ~/.mongodb/mongosh/config and change terminal mongosh too.
    -- The cap stops a bare find() on a huge collection from flooding the buffer; `it` pages on.
    M.request(name, 'prompt = ""; config.set("inspectDepth", 100); DBQuery.shellBatchSize = 10000', function() end)
    M.request(name, EXPORT_JS, function() end)
    return s
end

send_next = function(s)
    if s.current or #s.queue == 0 then return end
    s.current = table.remove(s.queue, 1)
    s.current.started = vim.uv.hrtime()
    vim.fn.chansend(s.job, s.current.code .. '\nprint("' .. END:gsub('\30', '\\x1e') .. s.current.id .. '")\n')
end

function M.request(name, code, cb)
    local s = sessions[name]
    if not s then
        local err
        s, err = start(name)
        if not s then return cb('// ' .. err, 0) end
    end
    s.ids = s.ids + 1
    table.insert(s.queue, { id = s.ids, code = code, cb = cb })
    send_next(s)
end

function M.restart(name)
    local s = sessions[name]
    if s then
        sessions[name] = nil
        vim.fn.jobstop(s.job)
    end
    vim.notify('mongosh ' .. name .. ' restarted')
end

--[[ Results split ]]

local results = {} -- name -> buf

local function results_buf(name)
    local buf = results[name]
    if buf and vim.api.nvim_buf_is_valid(buf) then return buf end
    buf = vim.api.nvim_create_buf(false, true)
    vim.bo[buf].filetype = 'javascript'
    vim.bo[buf].bufhidden = 'hide'
    pcall(vim.api.nvim_buf_set_name, buf, 'mongo://' .. name .. '/results')
    results[name] = buf
    return buf
end

local function winbar(name)
    local label = is_prod(name) and '%#DiagnosticError# PROD %* ' or '%#DiagnosticOk# local %* '
    return label .. name
end

local function show_results(name, focus)
    local buf = results_buf(name)
    local win = vim.fn.bufwinid(buf)
    if win == -1 then
        local from = vim.api.nvim_get_current_win()
        vim.cmd('botright vsplit')
        win = vim.api.nvim_get_current_win()
        vim.api.nvim_win_set_buf(win, buf)
        vim.wo[win].winbar = winbar(name) .. ' · results'
        vim.wo[win].number = false
        vim.wo[win].foldmethod = 'indent'
        vim.wo[win].foldlevel = 99
        if not focus then vim.api.nvim_set_current_win(from) end
    elseif focus then
        vim.api.nvim_set_current_win(win)
    end
    return buf, win
end

local function write_results(name, lines)
    local buf, win = show_results(name, false)
    vim.bo[buf].modifiable = true
    vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
    vim.bo[buf].modifiable = false
    vim.api.nvim_win_set_cursor(win, { 1, 0 })
end

--[[ Running code ]]

local function is_shell_line(line) return vim.regex([[^\s*\(use\|show\|it\|exit\)\>]]):match_str(line) ~= nil end

-- Refuse incomplete code: mongosh would wait for the rest and swallow our end marker.
local function syntax_error(code)
    local js = {}
    for _, l in ipairs(vim.split(code, '\n')) do
        table.insert(js, is_shell_line(l) and '' or l)
    end
    local ok, parser = pcall(vim.treesitter.get_string_parser, table.concat(js, '\n'), 'javascript')
    if not ok then return nil end
    local root = parser:parse()[1]:root()
    if not root:has_error() then return nil end
    local bad
    local function walk(node)
        if bad then return end
        if node:type() == 'ERROR' or node:missing() then
            bad = node
            return
        end
        for child in node:iter_children() do
            walk(child)
        end
    end
    walk(root)
    local row = bad and select(1, bad:range()) or 0
    return ('syntax error near line %d of the query — not sent'):format(row + 1)
end

local write_pattern = vim.regex(
    [[\v\.(insert\w*|update\w*|replace\w*|delete\w*|remove|drop\w*|create\w*|rename\w*|bulkWrite|findOneAnd\w+|findAndModify|hideIndex|unhideIndex)\s*\(|dropDatabase|\$out>|\$merge>|db\.(runCommand|adminCommand)]]
)

local function looks_like_write(code)
    for _, l in ipairs(vim.split(code, '\n')) do
        if not l:match('^%s*//') and write_pattern:match_str(l) then return true end
    end
    return false
end

-- Syntax check + prod write guard; true when the code may be sent.
local function cleared(name, code)
    if code == '' then return false end
    local err = syntax_error(code)
    if err then
        vim.notify(err, vim.log.levels.ERROR)
        return false
    end
    if is_prod(name) and looks_like_write(code) then
        local pick = vim.fn.confirm(('This looks like a WRITE on PROD (%s). Run it?'):format(name), '&No\n&Yes', 1)
        if pick ~= 2 then
            vim.notify('not run')
            return false
        end
    end
    return true
end

function M.run(name, code)
    code = vim.trim(code)
    if not cleared(name, code) then return end
    local first = vim.split(code, '\n')[1]
    write_results(name, { ('// running on %s… %s'):format(name, first) })
    M.request(name, code, function(out, ms)
        local lines = { ('// %s · %d ms · %s · %s'):format(name, ms, os.date('%H:%M:%S'), first) }
        if out == '' then out = '// (no output)' end
        vim.list_extend(lines, vim.split(out, '\n'))
        write_results(name, lines)
    end)
end

-- Re-runs the code with its last statement's value handed to __mexport. Re-running (not reading
-- the results split) because the split is display text, capped at 10,000 rows.
function M.export(name, code)
    code = vim.trim(code)
    if not cleared(name, code) then return end
    local root = vim.treesitter.get_string_parser(code, 'javascript'):parse()[1]:root()
    local last = root:named_child(root:named_child_count() - 1)
    if not last or last:type() ~= 'expression_statement' then
        return vim.notify('export needs the last statement to be a query, like db.x.find(…)', vim.log.levels.ERROR)
    end
    local start_byte = select(3, last:start())
    local expr = vim.treesitter.get_node_text(last:named_child(0), code)
    vim.ui.select({ 'csv', 'json' }, { prompt = 'Export format' }, function(fmt)
        if not fmt then return end
        local default = ('%s/mongo-%s-%s.%s'):format(vim.fn.expand('~/Downloads'), name, os.date('%Y%m%d-%H%M%S'), fmt)
        vim.ui.input({ prompt = 'Export to: ', default = default, completion = 'file' }, function(path)
            if not path or path == '' then return end
            path = vim.fn.fnamemodify(vim.fn.expand(path), ':p')
            local call = ('__mexport(%s, %s, %q)'):format(expr, vim.json.encode(path), fmt)
            write_results(name, { ('// exporting on %s… %s'):format(name, path) })
            M.request(name, code:sub(1, start_byte) .. call, function(out, ms)
                local lines = { ('// %s · %d ms · %s · export'):format(name, ms, os.date('%H:%M:%S')) }
                vim.list_extend(lines, vim.split(out, '\n'))
                write_results(name, lines)
            end)
        end)
    end)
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
    local s, e = vim.fn.getpos('v'), vim.fn.getpos('.')
    local lines = vim.fn.getregion(s, e, { type = vim.fn.mode() })
    vim.api.nvim_feedkeys(vim.keycode('<Esc>'), 'nx', false)
    return table.concat(lines, '\n')
end

--[[ Collection picker ]]

function M.pick_collection(name)
    M.request(name, 'print(JSON.stringify(db.getCollectionNames().sort()))', function(out)
        local ok, names = pcall(vim.json.decode, out:match('%[.*%]') or '')
        if not ok then return vim.notify('could not list collections:\n' .. out, vim.log.levels.ERROR) end
        vim.ui.select(names, { prompt = 'Collection (' .. name .. ')' }, function(choice)
            if not choice then return end
            vim.api.nvim_put({ ('db[%q]'):format(choice) }, 'c', true, true)
        end)
    end)
end

--[[ Query buffers ]]

local function attach(buf)
    local name = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(buf), ':t'):match('^(.-)%.mongo%.js$')
    if not name or not connections[name] then return end
    vim.b[buf].mongo_conn = name
    local function map(mode, lhs, fn, desc) vim.keymap.set(mode, lhs, fn, { buffer = buf, desc = desc }) end
    map('n', '<CR>', function() M.run(name, paragraph()) end, 'Mongo: run paragraph')
    map('x', '<CR>', function() M.run(name, selection()) end, 'Mongo: run selection')
    map('n', '<leader>Mc', function() M.pick_collection(name) end, 'Mongo: insert collection')
    map('n', '<leader>Mx', function() M.restart(name) end, 'Mongo: restart mongosh')
    map('n', '<leader>Me', function() M.export(name, paragraph()) end, 'Mongo: export result')
    map('x', '<leader>Me', function() M.export(name, selection()) end, 'Mongo: export selection')
    map('n', '<leader>Mr', function()
        local win = vim.fn.bufwinid(results_buf(name))
        if win ~= -1 then
            vim.api.nvim_win_close(win, false)
        else
            show_results(name, false)
        end
    end, 'Mongo: toggle results')
end

-- ~/.mongoshrc.js rewrites collections.d.ts on connect and on `use`. Keep that file open in a
-- hidden buffer and reload it on change, so the TS server sees the new names immediately.
local types_buf, watcher
local function watch_types()
    if watcher or vim.fn.filereadable(types_file) == 0 then return end
    types_buf = vim.fn.bufadd(types_file)
    vim.bo[types_buf].buflisted = false
    vim.fn.bufload(types_buf)
    watcher = vim.uv.new_fs_event()
    watcher:start(
        types_file,
        {},
        vim.schedule_wrap(function()
            if vim.api.nvim_buf_is_valid(types_buf) then vim.cmd.checktime(types_buf) end
        end)
    )
end

function M.open(name)
    if not name or name == '' then
        return vim.ui.select(conn_names, { prompt = 'Mongo connection' }, function(c)
            if c then M.open(c) end
        end)
    end
    if not connections[name] then return vim.notify('unknown connection ' .. name, vim.log.levels.ERROR) end
    vim.cmd.edit(vim.fn.fnameescape(dir .. '/' .. name .. '.mongo.js'))
end

function M.setup()
    vim.api.nvim_create_user_command('Mongo', function(o) M.open(o.args) end, {
        nargs = '?',
        complete = function() return conn_names end,
        desc = 'Open a Mongo query file',
    })
    vim.api.nvim_create_autocmd({ 'BufReadPost', 'BufNewFile' }, {
        pattern = '*.mongo.js',
        group = vim.api.nvim_create_augroup('mongo_query', { clear = true }),
        callback = function(ev) attach(ev.buf) end,
    })
    vim.api.nvim_create_autocmd('BufWinEnter', {
        pattern = '*.mongo.js',
        group = 'mongo_query',
        callback = function(ev)
            local name = vim.b[ev.buf].mongo_conn
            if not name then return end
            vim.wo.winbar = winbar(name) .. ' · %t'
            watch_types()
        end,
    })
    vim.keymap.set('n', '<leader>Mo', function() M.open() end, { desc = 'Open query file' })
end

return M
