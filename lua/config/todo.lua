--[[ Todo list (~/Documents/Notes/todo.md, opened by Super+T in Hyprland: ~/.config/hypr/scripts/todo)
     - Enter on a task line starts a new "- [ ] " task (native 'comments' continuation)
     - <leader>x / <C-x> toggles done; done tasks get "✓ YYYY-MM-DD" stamped
     - type @ in insert mode for date completion: @today @tomorrow @mon..@sun @nextweek
     - due dates are coloured: overdue red, today orange (undone tasks only)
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
    for k, v in ipairs(out) do out[k] = { word = v[1], date = iso(v[2]) } end
    return out
end

local source = {}
function source:get_trigger_characters() return { '@' } end
function source:get_keyword_pattern() return [[@\w*]] end
function source:complete(_, callback)
    local items = {}
    for _, d in ipairs(M.dates()) do
        items[#items + 1] = { label = '@' .. d.word, filterText = '@' .. d.word, insertText = '@' .. d.date, detail = d.date }
    end
    callback(items)
end

-- Toggle "[ ]" <-> "[x]" on the line, adding/removing the done stamp.
function M.toggle_line(line)
    if line:match('^%s*[-*] %[ %]') then
        return (line:gsub('%[ %]', '[x]', 1)) .. ' ✓ ' .. iso()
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

local function paint(buf)
    vim.api.nvim_buf_clear_namespace(buf, ns, 0, -1)
    local today = iso()
    for i, line in ipairs(vim.api.nvim_buf_get_lines(buf, 0, -1, false)) do
        if line:match('^%s*[-*] %[ %]') then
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
        group = group, buffer = buf, command = 'silent! write',
    })
end

-- <leader>n: open the task's notes file, creating it (and the link) the first time.
local function notes()
    local line = vim.api.nvim_get_current_line()
    local rel = line:match('%[notes%]%((.-)%)')
    if not rel then
        local text = line:gsub('^%s*[-*] %[.%]%s*', ''):gsub(' ✓ %d+%-%d+%-%d+$', ''):gsub('@%d%d%d%d%-%d%d%-%d%d', '')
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
    if vim.uv.fs_stat(path) == nil then
        vim.fn.writefile({ '# ' .. (M.title or rel), '', '' }, path)
    end
    vim.cmd('edit ' .. vim.fn.fnameescape(path))
end

local function setup_buffer(ev)
    local buf = ev.buf
    vim.keymap.set('n', '<leader>n', notes, { buffer = buf, desc = 'Todo: open/create notes' })
    vim.opt_local.comments = 'b:- [ ],b:-'
    vim.opt_local.formatoptions:append('ro')
    vim.opt_local.autowriteall = true
    vim.keymap.set({ 'n', 'i' }, '<C-x>', toggle, { buffer = buf, desc = 'Todo: toggle done' })
    vim.keymap.set('n', '<leader>x', toggle, { buffer = buf, desc = 'Todo: toggle done' })
    hide_map(buf)

    local group = vim.api.nvim_create_augroup('todo_buf_' .. buf, { clear = true })
    vim.api.nvim_create_autocmd({ 'TextChanged', 'TextChangedI', 'BufEnter', 'FocusGained' }, {
        group = group, buffer = buf, callback = function() paint(buf) end,
    })
    autosave(buf, group)
    vim.api.nvim_create_autocmd('InsertEnter', {
        group = group, buffer = buf, once = true,
        callback = function()
            local ok, cmp = pcall(require, 'cmp')
            if not ok then return end
            if not M.registered then
                cmp.register_source('todo_dates', source)
                M.registered = true
            end
            cmp.setup.buffer({ sources = { { name = 'todo_dates' }, { name = 'path' } } })
        end,
    })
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
        if vim.api.nvim_buf_get_name(b) ~= FILE and vim.bo[b].buflisted then
            pcall(vim.api.nvim_buf_delete, b, {})
        end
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
