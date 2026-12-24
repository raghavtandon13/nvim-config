--[[ Todo list (~/Documents/Notes/todo.md, opened by Super+T in Hyprland: ~/.config/hypr/scripts/todo)
     - Enter on a task line starts a new "- [ ] " task (native 'comments' continuation)
     - <leader>x / <C-x> toggles done; done tasks get "✓ YYYY-MM-DD" stamped
     - type @ in insert mode for date completion: @today @tomorrow @mon..@sun @nextweek
     - due dates are coloured: overdue red, today orange (undone tasks only)
     - <leader>p marks a task pending [-] (parks it under "## Waiting"); again = back to open
     - <leader>a archives finished top-level tasks to Notes/todo-archive.md
     - <leader>n on a task creates/opens its notes file (Notes/todo/<slug>.md) and links it on the line
     - autosaves (todo + notes files); q in normal mode hides the window ]]
local M = {}
local DIR = vim.fn.expand('~/Documents/Notes')
local FILE = DIR .. '/todo.md'
local NOTES = DIR .. '/todo' -- per-task notes; links in todo.md are relative (todo/<slug>.md)
local ns = vim.api.nvim_create_namespace('todo_dates')

local function iso(t) return os.date('%Y-%m-%d', t) end

-- Words offered after "@", each resolved to an ISO date when completion opens.
function M.dates(now)
    now = now or os.time()
    local day = 86400
    local out = { { 'today', now }, { 'tomorrow', now + day }, { 'nextweek', now + 7 * day } }
    local wday = tonumber(os.date('%w', now)) -- 0 = Sunday
    for i, name in ipairs({ 'sun', 'mon', 'tue', 'wed', 'thu', 'fri', 'sat' }) do
        local ahead = (i - 1 - wday) % 7
        if ahead == 0 then ahead = 7 end -- "@mon" on a Monday means next Monday
        out[#out + 1] = { name, now + ahead * day }
    end
    for k, v in ipairs(out) do
        out[k] = { word = v[1], date = iso(v[2]) }
    end
    return out
end

-- blink.cmp source (this module is the provider): words after "@" become dates
function M.new() return setmetatable({}, { __index = M }) end
function M:get_trigger_characters() return { '@' } end
function M:get_completions(ctx, callback)
    local items = {}
    local row, col = ctx.cursor[1] - 1, ctx.cursor[2]
    local at = ctx.line:sub(1, col):find('@%w*$')
    if at then
        local range = { start = { line = row, character = at - 1 }, ['end'] = { line = row, character = col } }
        for _, d in ipairs(M.dates()) do
            items[#items + 1] = {
                label = '@' .. d.word,
                filterText = '@' .. d.word,
                textEdit = { range = range, newText = '@' .. d.date },
                detail = d.date,
            }
        end
    end
    callback({ items = items, is_incomplete_forward = false, is_incomplete_backward = false })
end

-- Toggle "[ ]" <-> "[x]" on the line, adding/removing the done stamp.
function M.toggle_line(line)
    if line:match('^%s*[-*] %[[ %-]%]') then
        return (line:gsub('%[[ %-]%]', '[x]', 1)) .. ' ✓ ' .. iso()
    elseif line:match('^%s*[-*] %[x%]') then
        return (line:gsub('%[x%]', '[ ]', 1):gsub(' ✓ %d+%-%d+%-%d+$', ''))
    end
    return line
end

local function toggle()
    local row = vim.api.nvim_win_get_cursor(0)[1]
    local line = vim.api.nvim_get_current_line()
    vim.api.nvim_buf_set_lines(0, row - 1, row, false, { M.toggle_line(line) })
end

-- A task block = the task line plus the indented lines under it.
local function block_end(lines, i)
    local j = i
    while lines[j + 1] and lines[j + 1]:match('^%s+%S') do j = j + 1 end
    return j
end

local WAIT = '## Waiting'

-- Pending ("[-]", waiting on someone else). A top-level task moves into the
-- Waiting section at the bottom; moving it again puts it back above. A subtask
-- only flips state in place. Pure: takes and returns the buffer lines.
function M.pend(lines, i)
    local sub = lines[i]:match('^%s+[-*] %[([ %-])%]')
    if sub then
        lines[i] = lines[i]:gsub('%[[ %-]%]', sub == ' ' and '[-]' or '[ ]', 1)
        return lines
    end
    local state = lines[i]:match('^[-*] %[([ %-])%]')
    if not state then return nil end
    local block = vim.list_slice(lines, i, block_end(lines, i))
    block[1] = block[1]:gsub('%[[ %-]%]', state == ' ' and '[-]' or '[ ]', 1)
    for _ = 1, #block do table.remove(lines, i) end
    local w
    for k, l in ipairs(lines) do
        if l == WAIT then w = k end
    end
    local at
    if state == ' ' then
        if not w then
            if lines[#lines] ~= '' then lines[#lines + 1] = '' end
            lines[#lines + 1] = WAIT
            w = #lines
        end
        at = #lines
        while lines[at] == '' and at > w do at = at - 1 end
    else
        at = (w or #lines + 1) - 1
        while at > 0 and lines[at] == '' do at = at - 1 end
    end
    for k, l in ipairs(block) do table.insert(lines, at + k, l) end
    return lines
end

-- Top-level done tasks (with their subtasks) leave the list, unless a subtask is still open.
function M.archive(lines)
    local keep, moved, i = {}, {}, 1
    while i <= #lines do
        local j = block_end(lines, i)
        local blk = vim.list_slice(lines, i, j)
        local open = false
        for k = 2, #blk do
            if blk[k]:match('^%s*[-*] %[[ %-]%]') then open = true end
        end
        vim.list_extend(lines[i]:match('^[-*] %[x%]') and not open and moved or keep, blk)
        i = j + 1
    end
    return keep, moved
end

local function pending()
    local row = vim.api.nvim_win_get_cursor(0)[1]
    local new = M.pend(vim.api.nvim_buf_get_lines(0, 0, -1, false), row)
    if not new then return vim.notify('Todo: put the cursor on a task first') end
    vim.api.nvim_buf_set_lines(0, 0, -1, false, new)
    vim.api.nvim_win_set_cursor(0, { math.min(row, #new), 0 })
end

local function archive()
    local keep, moved = M.archive(vim.api.nvim_buf_get_lines(0, 0, -1, false))
    if #moved == 0 then return vim.notify('Todo: nothing done to archive') end
    local file = DIR .. '/todo-archive.md'
    local arch = vim.uv.fs_stat(file) and vim.fn.readfile(file) or { '# Todo archive' }
    local day, last = '## ' .. iso(), nil
    for _, l in ipairs(arch) do
        if l:match('^## ') then last = l end
    end
    if last ~= day then vim.list_extend(arch, { '', day }) end
    vim.list_extend(arch, moved)
    vim.fn.writefile(arch, file) -- archive first: a failed write must not lose tasks
    local row = vim.api.nvim_win_get_cursor(0)[1]
    vim.api.nvim_buf_set_lines(0, 0, -1, false, keep)
    vim.api.nvim_win_set_cursor(0, { math.min(row, #keep), 0 })
    vim.notify('Todo: archived ' .. #moved .. ' lines to todo-archive.md')
end

local function paint(buf)
    vim.api.nvim_buf_clear_namespace(buf, ns, 0, -1)
    local today = iso()
    for i, line in ipairs(vim.api.nvim_buf_get_lines(buf, 0, -1, false)) do
        if line:match('^%s*[-*] %[%-%]') then
            vim.api.nvim_buf_set_extmark(buf, ns, i - 1, 0, { end_col = #line, hl_group = 'Comment' })
        elseif line:match('^%s*[-*] %[ %]') then
            for s, date, e in line:gmatch('()@(%d%d%d%d%-%d%d%-%d%d)()') do
                -- ISO dates compare correctly as plain strings
                local hl = date < today and 'DiagnosticError' or date == today and 'DiagnosticWarn' or 'DiagnosticHint'
                vim.api.nvim_buf_set_extmark(buf, ns, i - 1, s - 1, { end_col = e - 1, hl_group = hl })
            end
        end
    end
end

local function hide_map(buf)
    vim.keymap.set('n', 'q', function()
        vim.cmd('silent! write')
        vim.fn.jobstart({ vim.fn.expand('~/.config/hypr/scripts/todo') })
    end, { buffer = buf, desc = 'Todo: save and hide' })
end

local function autosave(buf, group)
    vim.api.nvim_create_autocmd({ 'InsertLeave', 'TextChanged', 'FocusLost' }, {
        group = group,
        buffer = buf,
        command = 'silent! write',
    })
end

-- <leader>n: open the task's notes file, creating it (and the link) the first time.
local function notes()
    local line = vim.api.nvim_get_current_line()
    local rel = line:match('%[notes%]%((.-)%)')
    if not rel then
        local text =
            line:gsub('^%s*[-*] %[.%]%s*', ''):gsub(' ✓ %d+%-%d+%-%d+$', ''):gsub('@%d%d%d%d%-%d%d%-%d%d', '')
        local slug = text:lower():gsub('[^%w]+', '-'):gsub('^-+', ''):gsub('-+$', ''):sub(1, 60):gsub('-+$', '')
        if slug == '' then return vim.notify('Todo: put the cursor on a task first') end
        rel = 'todo/' .. slug .. '.md'
        local row = vim.api.nvim_win_get_cursor(0)[1]
        vim.api.nvim_buf_set_lines(0, row - 1, row, false, { line .. ' [notes](' .. rel .. ')' })
        M.title = vim.trim(text)
    end
    local path = DIR .. '/' .. rel
    vim.fn.mkdir(NOTES, 'p')
    vim.cmd('silent! write')
    if vim.uv.fs_stat(path) == nil then vim.fn.writefile({ '# ' .. (M.title or rel), '', '' }, path) end
    vim.cmd('edit ' .. vim.fn.fnameescape(path))
end

local function setup_buffer(ev)
    local buf = ev.buf
    vim.keymap.set('n', '<leader>n', notes, { buffer = buf, desc = 'Todo: open/create notes' })
    vim.opt_local.comments = 'b:- [ ],b:-'
    vim.opt_local.formatoptions:append('ro')
    vim.opt_local.autowriteall = true
    vim.keymap.set({ 'n', 'i' }, '<C-x>', toggle, { buffer = buf, desc = 'Todo: toggle done' })
    vim.keymap.set('n', '<leader>p', pending, { buffer = buf, desc = 'Todo: pending / back to open' })
    vim.keymap.set('n', '<leader>a', archive, { buffer = buf, desc = 'Todo: archive done tasks' })
    vim.keymap.set('n', '<leader>x', toggle, { buffer = buf, desc = 'Todo: toggle done' })
    hide_map(buf)

    local group = vim.api.nvim_create_augroup('todo_buf_' .. buf, { clear = true })
    vim.api.nvim_create_autocmd({ 'TextChanged', 'TextChangedI', 'BufEnter', 'FocusGained' }, {
        group = group,
        buffer = buf,
        callback = function() paint(buf) end,
    })
    autosave(buf, group)
    vim.b[buf].completion_sources = { 'todo_dates', 'path' }
    paint(buf)
end

vim.api.nvim_create_autocmd({ 'BufReadPost', 'BufNewFile' }, {
    group = vim.api.nvim_create_augroup('todo_file', { clear = true }),
    pattern = FILE,
    callback = setup_buffer,
})

-- Called by scripts/todo before hiding: back to the main list, every other buffer closed.
function M.reset()
    vim.cmd('stopinsert | silent! wall')
    vim.cmd('edit ' .. vim.fn.fnameescape(FILE))
    for _, b in ipairs(vim.api.nvim_list_bufs()) do
        if vim.api.nvim_buf_get_name(b) ~= FILE and vim.bo[b].buflisted then pcall(vim.api.nvim_buf_delete, b, {}) end
    end
    return 0
end

-- Notes files opened from a task get the same autosave and q-to-hide.
vim.api.nvim_create_autocmd('BufReadPost', {
    group = vim.api.nvim_create_augroup('todo_notes', { clear = true }),
    pattern = NOTES .. '/*.md',
    callback = function(ev)
        hide_map(ev.buf)
        autosave(ev.buf, vim.api.nvim_create_augroup('todo_notes_' .. ev.buf, { clear = true }))
    end,
})

return M
