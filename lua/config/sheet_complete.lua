-- blink.cmp source for :Sheet query files: data columns + DuckDB keywords/functions.
-- No LSP here: no server can read the columns of a CSV or Excel file.
local source, cache = {}, {}

function source.new() return setmetatable({}, { __index = source }) end

function source:get_completions(_, done)
    local function callback(items)
        done({ items = items, is_incomplete_forward = false, is_incomplete_backward = false })
    end
    local from = vim.b.sheet_from
    if not from then return callback({}) end
    -- shortcut: columns cached until restart; key on mtime if file headers start changing.
    if cache[from] then return callback(cache[from]) end
    local load = from:match('^read_xlsx') and 'LOAD excel; ' or ''
    local sql = string.format(
        [[%sSELECT column_name AS word, 'column' AS kind FROM (DESCRIBE SELECT * FROM %s)
        UNION ALL SELECT upper(keyword_name), 'keyword' FROM duckdb_keywords()
        UNION ALL SELECT DISTINCT function_name, 'function' FROM duckdb_functions() WHERE regexp_matches(function_name, '^[a-z]\w*$')]],
        load,
        from
    )
    vim.system(
        { 'duckdb', '-json', '-c', sql },
        { text = true },
        vim.schedule_wrap(function(res)
            if res.code ~= 0 then
                vim.notify('sheet completion: ' .. res.stderr, vim.log.levels.WARN)
                return callback({})
            end
            local kinds = require('blink.cmp.types').CompletionItemKind
            local kind = { column = kinds.Field, keyword = kinds.Keyword, ['function'] = kinds.Function }
            local items = { { label = 'data', kind = kinds.Struct } }
            for _, row in ipairs(vim.json.decode(res.stdout)) do
                local text = row.word
                if row.kind == 'column' and not text:match('^[%a_][%w_]*$') then
                    text = '"' .. text:gsub('"', '""') .. '"'
                end
                items[#items + 1] = { label = row.word, insertText = text, kind = kind[row.kind] }
            end
            cache[from] = items
            callback(items)
        end)
    )
end

return source
