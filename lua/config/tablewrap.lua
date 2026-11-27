--[[ Word-wrapped markdown tables stored as real text.

     format(): rewrites every table as a pandoc grid table whose cells wrap in
     the file itself. Running it again re-fits after an edit or a resize.
     Used by :TableWrap and by conform as the markdown formatter.

     skin(): draws box-drawing glyphs over the grid table's ASCII borders,
     one cell for one cell, so nothing shifts and the cursor moves normally. ]]
local M = {}

local OUT = 'markdown-smart-subscript-simple_tables-multiline_tables-pipe_tables' -- leaves grid tables
local RULE = '^%s*%-%-%-%-+%s*$' -- solid dash line around an old multiline table (frontmatter `---` is too short)

local function wrap(lines, from, width)
    local res = vim.system(
        { 'pandoc', '-f', from, '-t', OUT, '--columns=' .. width },
        { stdin = table.concat(lines, '\n') }
    ):wait()
    if res.code ~= 0 then return nil end
    local out = vim.split(vim.trim(res.stdout), '\n')
    for i, l in ipairs(out) do
        out[i] = l:gsub('%s+$', '')
    end
    return out
end

--- Calls fn(first, last) for every table outside code fences (1-based, inclusive).
local function each_table(lines, fn)
    local i, fence = 1, nil
    while i <= #lines do
        local line = lines[i]
        local mark = line:match('^%s*(```+)') or line:match('^%s*(~~~+)')
        if mark and (not fence or mark:sub(1, 1) == fence:sub(1, 1) and #mark >= #fence) then
            fence = not fence and mark or nil
        end
        local last
        if not fence and line:match('^%s*[|+]') then -- pipe or grid table: consecutive | / + lines
            last = i
            while lines[last + 1] and lines[last + 1]:match('^%s*[|+]') do
                last = last + 1
            end
        elseif not fence and line:match(RULE) and lines[i + 1] and lines[i + 1]:match('%S') then
            for j = i + 1, #lines do
                if lines[j]:match(RULE) then
                    last = j
                    break
                end
            end
        end
        i = (last and fn(i, last) ~= false) and last + 1 or i + 1
    end
end

--- Returns `lines` with every table re-wrapped to `width` columns.
function M.format(lines, width)
    local out, done = {}, 0
    each_table(lines, function(first, last)
        -- gfm sizes pipe-table columns by content; grid/multiline tables need pandoc's own reader
        local wrapped = wrap(vim.list_slice(lines, first, last), lines[first]:match('^%s*|') and 'gfm' or 'markdown-smart', width)
        if not wrapped then return false end
        vim.list_extend(out, vim.list_slice(lines, done + 1, first - 1))
        vim.list_extend(out, wrapped)
        done = last
    end)
    return vim.list_extend(out, vim.list_slice(lines, done + 1, #lines))
end

--- Text width of the window showing `buf` (or the current one).
function M.width(buf)
    local win = vim.fn.bufwinid(buf or 0)
    win = win ~= -1 and win or vim.api.nvim_get_current_win()
    return vim.api.nvim_win_get_width(win) - vim.fn.getwininfo(win)[1].textoff - 1
end

--[[ A grid table is one markdown paragraph, so treesitter would parse its
     cells as inline markdown and both nvim and markview would hide markup
     (`**`, backticks...) inside it. That shifts the text off the borders. So
     paragraphs that start with a grid border get no inline parse at all. ]]
local GRID_TOP = '^%s*%+[-=+]+%+%s*$'
-- Used as `#not-grid-table?`: nvim strips the `not-` and negates the result itself
vim.treesitter.query.add_predicate('grid-table?', function(match, _, source, pred)
    local node = match[pred[2]]
    node = type(node) == 'table' and node[1] or node
    if not node or type(source) ~= 'number' then return false end
    local row = node:range()
    return (vim.api.nvim_buf_get_lines(source, row, row + 1, false)[1] or ''):match(GRID_TOP) ~= nil
end, { force = true })
do
    local text = {}
    for _, f in ipairs(vim.treesitter.query.get_files('markdown', 'injections')) do
        text[#text + 1] = table.concat(vim.fn.readfile(f), '\n')
    end
    local query, n = table.concat(text, '\n'):gsub(
        '(%[%s*%(inline%)%s*%(pipe_table_cell%)%s*%] @injection.content)',
        '%1\n  (#not-grid-table? @injection.content)'
    )
    if n == 1 then vim.treesitter.query.set('markdown', 'injections', query) end -- query changed upstream: leave it alone
end

local ns = vim.api.nvim_create_namespace('tablewrap')
vim.api.nvim_set_hl(0, 'TableWrapBorder', { link = 'FloatBorder', default = true })
-- Each style gets its own theme color too, so they stay distinct even without an italic font
local function set_styles()
    local used = {}
    local function fg(...) -- first color among these groups that no other style uses yet
        for _, group in ipairs({ ... }) do
            local c = vim.api.nvim_get_hl(0, { name = group, link = false }).fg
            if c and not used[c] then
                used[c] = true
                return c
            end
        end
    end
    vim.api.nvim_set_hl(0, 'TableWrapCode', { link = 'MarkviewInlineCode' })
    vim.api.nvim_set_hl(0, 'TableWrapMark', { link = 'Search' })
    vim.api.nvim_set_hl(0, 'TableWrapUrl', { link = 'Comment' })
    local link = vim.api.nvim_get_hl(0, { name = '@markup.link.label', link = false })
    vim.api.nvim_set_hl(0, 'TableWrapLink', link)
    used[link.fg or -1] = true
    used[vim.api.nvim_get_hl(0, { name = 'Normal', link = false }).fg or -1] = true
    local colors = { 'DiagnosticError', 'DiagnosticWarn', 'DiagnosticInfo', 'DiagnosticHint', 'Title', 'Special', 'Constant', 'String' }
    vim.api.nvim_set_hl(0, 'TableWrapBold', { bold = true, fg = fg(unpack(colors)) })
    vim.api.nvim_set_hl(0, 'TableWrapItalic', { italic = true, fg = fg(unpack(colors)) })
    vim.api.nvim_set_hl(0, 'TableWrapBoldItalic', { bold = true, italic = true, fg = fg(unpack(colors)) })
    vim.api.nvim_set_hl(0, 'TableWrapStrike', { strikethrough = true, fg = vim.api.nvim_get_hl(0, { name = 'Comment', link = false }).fg })
end
set_styles()
vim.api.nvim_create_autocmd('ColorScheme', { callback = set_styles })

--[[ Inline styling inside grid tables. Markers are drawn over with blanks
     (same width), so styling never moves text off the bars. Earlier entries
     win: code first so nothing inside it is styled, *** before ** before *.
     open/close = marker widths; `word` = must not touch a letter (snake_case
     stays plain); `url` = the `](...)` tail is dimmed, not blanked. [^|] keeps
     a span inside one cell. ]]
local SPANS = {
    { pat = '()`[^`|]+`()', open = 1, close = 1, hl = 'TableWrapCode' },
    { pat = '()\\%p()', open = 1, close = 0 }, -- pandoc's `\*` escapes: show just the character
    { pat = '()%*%*%*[^|*%s][^|]-%*%*%*()', open = 3, close = 3, hl = 'TableWrapBoldItalic' },
    { pat = '()___[^|_%s][^|]-___()', open = 3, close = 3, hl = 'TableWrapBoldItalic', word = true },
    { pat = '()%*%*[^|*%s][^|]-%*%*()', open = 2, close = 2, hl = 'TableWrapBold' },
    { pat = '()__[^|_%s][^|]-__()', open = 2, close = 2, hl = 'TableWrapBold', word = true },
    { pat = '()%*[^|*%s][^|*]-%*()', open = 1, close = 1, hl = 'TableWrapItalic' },
    { pat = '()_[^|_%s][^|_]-_()', open = 1, close = 1, hl = 'TableWrapItalic', word = true },
    { pat = '()~~[^|~%s][^|]-~~()', open = 2, close = 2, hl = 'TableWrapStrike' },
    { pat = '()==[^|=%s][^|]-==()', open = 2, close = 2, hl = 'TableWrapMark' },
    { pat = '()%[[^|%]]+%]%([^|)%s]+%)()', open = 1, url = true, hl = 'TableWrapLink' },
}

--- Calls fn(from, to, span) for each styled span in `line` (0-based, end-exclusive), no overlaps.
local function each_span(line, fn)
    local taken = {}
    for _, s in ipairs(SPANS) do
        for from, to in line:gmatch(s.pat) do
            from, to = from - 1, to - 1
            local free = not (s.word and (line:sub(from, from):match('%w') or line:sub(to + 1, to + 1):match('%w')))
            for b = from, to - 1 do
                free = free and not taken[b]
            end
            if free then
                for b = from, to - 1 do
                    taken[b] = true
                end
                fn(from, to, s)
            end
        end
    end
end

--- Overlay chunks for one cell given as its per-line pieces: markers dropped,
--- text styled (spans may run across lines), each line padded to its width.
local function styled(segs)
    local cell = table.concat(segs, '\n')
    local spans = {}
    each_span(cell, function(from, to, s) spans[#spans + 1] = { from, to, s } end)
    table.sort(spans, function(x, y) return x[1] < y[1] end)
    local chunks, pos = {}, 0
    for _, sp in ipairs(spans) do
        local from, to, s = sp[1], sp[2], sp[3]
        chunks[#chunks + 1] = { cell:sub(pos + 1, from) }
        if s.url then
            local close = cell:find(']', from + 1, true)
            chunks[#chunks + 1] = { cell:sub(from + 2, close - 1), s.hl }
            chunks[#chunks + 1] = { cell:sub(close + 1, to), 'TableWrapUrl' }
        else
            chunks[#chunks + 1] = { cell:sub(from + s.open + 1, to - s.close), s.hl }
        end
        pos = to
    end
    chunks[#chunks + 1] = { cell:sub(pos + 1) }
    local out = { {} }
    for _, c in ipairs(chunks) do
        for j, part in ipairs(vim.split(c[1], '\n', { plain = true })) do
            if j > 1 then out[#out + 1] = {} end
            if part ~= '' then table.insert(out[#out], { part, c[2] }) end
        end
    end
    for i, line in ipairs(out) do
        local width = 0
        for _, c in ipairs(line) do
            width = width + vim.fn.strdisplaywidth(c[1])
        end
        line[#line + 1] = { (' '):rep(vim.fn.strdisplaywidth(segs[i]) - width) }
    end
    return out
end

-- Glyphs for a border line by position: { left, fill, cross, right }
local GLYPHS = {
    top = { '┌', '─', '┬', '┐' },
    mid = { '├', '─', '┼', '┤' },
    head = { '╞', '═', '╪', '╡' },
    bottom = { '└', '─', '┴', '┘' },
}

local function border(line, kind)
    local g = GLYPHS[kind]
    local s = line:gsub('[-=]', g[2]):gsub('%+', g[3])
    local lead = #line:match('^%s*')
    -- swap the outermost crosses for corners (each glyph is 3 bytes)
    return s:sub(1, lead) .. g[1] .. s:sub(lead + 4, -4) .. g[4]
end

--- Redraws the glyph skin over every grid table in `buf`.
-- shortcut: redraws the whole buffer on each change; fine for notes, limit to the visible range if big files lag.
function M.skin(buf)
    vim.api.nvim_buf_clear_namespace(buf, ns, 0, -1)
    -- in insert mode the cursor line shows its raw text, so you see exactly what you edit
    local raw_row = vim.api.nvim_get_current_buf() == buf and vim.fn.mode():match('^[iR]') and vim.fn.line('.') - 1
    local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
    local function mark(row, col, text, hl)
        vim.api.nvim_buf_set_extmark(buf, ns, row, col, {
            virt_text = { { text, hl or 'TableWrapBorder' } },
            virt_text_pos = 'overlay',
            hl_mode = 'combine',
        })
    end
    each_table(lines, function(first, last)
        if not lines[first]:match(GRID_TOP) then return end -- only grid tables get the skin
        local cols = {} -- byte offsets of the column bars, taken from the (ASCII) top border
        for c in lines[first]:gmatch('()%+') do
            cols[#cols + 1] = c - 1
        end
        local n = first
        while n <= last do
            if lines[n]:match('^%s*%+') then
                local line = lines[n]
                local kind = n == first and 'top' or n == last and 'bottom' or line:find('=') and 'head' or 'mid'
                mark(n - 1, #line:match('^%s*'), border(line, kind):sub(#line:match('^%s*') + 1))
                n = n + 1
            else
                local stop = n -- one table row: the content lines up to the next border
                while stop < last and not lines[stop + 1]:match('^%s*%+') do
                    stop = stop + 1
                end
                local bars, ok = {}, true
                for r = n, stop do -- cells may hold multibyte text, so map columns by character
                    bars[r] = {}
                    for _, c in ipairs(cols) do
                        local b = vim.fn.byteidx(lines[r], c)
                        if b >= 0 and lines[r]:sub(b + 1, b + 1) == '|' then table.insert(bars[r], b) end
                    end
                    ok = ok and #bars[r] == #cols
                end
                local cells = {} -- cells[r][k] = chunks for column k on line r
                for k = 1, ok and #cols - 1 or 0 do
                    local segs = {}
                    for r = n, stop do
                        segs[#segs + 1] = lines[r]:sub(bars[r][k] + 2, bars[r][k + 1])
                    end
                    for i, chunks in ipairs(styled(segs)) do
                        cells[n + i - 1] = cells[n + i - 1] or {}
                        cells[n + i - 1][k] = chunks
                    end
                end
                for r = n, stop do
                    if not ok or r - 1 == raw_row then -- line being typed on (or malformed): raw text, bars only
                        for _, b in ipairs(bars[r]) do
                            mark(r - 1, b, '│')
                        end
                    else -- whole line as one overlay: markers dropped, cells padded back to their width
                        local chunks = { { '│', 'TableWrapBorder' } }
                        for k = 1, #cols - 1 do
                            vim.list_extend(chunks, cells[r][k])
                            chunks[#chunks + 1] = { '│', 'TableWrapBorder' }
                        end
                        vim.api.nvim_buf_set_extmark(buf, ns, r - 1, bars[r][1], {
                            virt_text = chunks,
                            virt_text_pos = 'overlay',
                            hl_mode = 'combine',
                        })
                    end
                end
                n = stop + 1
            end
        end
    end)
end

return M
