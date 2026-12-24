--[[ Export the current buffer to PDF exactly as it looks in the editor.

Uses Neovim's built-in :TOhtml (the `nvim.tohtml` opt package) to snapshot the
buffer with its real highlights -- colorscheme, treesitter, markview conceal and
all -- then prints that HTML with headless Chromium.

This is a visual copy of the screen, not a typeset document. For a clean,
paper-friendly PDF of a markdown file use md-pdf.nvim (<leader>cP) instead.

    :ToPdf              -> <file>.pdf next to the buffer
    :ToPdf out.pdf      -> explicit path
    :ToPdf! ...         -> write the PDF but do not open it
    <leader>cs          -> /tmp/<file>-screenshot.pdf, opened
    <leader>ci          -> PNG image on the clipboard
                           (in visual mode, both take only the selected lines)
--]]

local M = {}

-- `vim.g.colors_name` is not enough to undo a theme switch: rose-pine reports
-- "rose-pine" for every variant and remembers the last one you asked for, so
-- re-applying that name gives you the variant you were trying to leave. The
-- ColorScheme event carries the name as actually invoked, so remember that.
M._current = vim.g.colors_name
vim.api.nvim_create_autocmd('ColorScheme', {
    group = vim.api.nvim_create_augroup('tohtmlpdf_colors', { clear = true }),
    callback = function(args)
        if not M._switching then M._current = args.match end
    end,
})

M.opts = {
    font_size = '8pt',
    -- Anything taller leaves gaps in the vertical table borders.
    line_height = 'normal',
    page_size = 'A4',
    -- Drawn as padding, so the editor background reaches the paper edge.
    page_margin = '12mm',
    -- Chromium keeps the editor background; set a colour here to override it.
    background = nil,
    -- Render under a different colorscheme, then restore. Dark themes flood the
    -- page with toner, so `:ToPdfLight` uses this to swap in a light variant.
    colorscheme = nil,
    open = true,
    -- Width markdown tables are fitted to. Fits A4 at the font size and margin above.
    table_columns = 108,
}

local BROWSERS = {
    'chromium',
    'chromium-browser',
    'google-chrome-stable',
    'google-chrome',
    'brave',
}

local function find_browser()
    for _, bin in ipairs(BROWSERS) do
        if vim.fn.executable(bin) == 1 then return bin end
    end
end

local function print_css(o)
    local css = {
        ('@page { size: %s; margin: 0; }'):format(o.page_size),
        'html, body { -webkit-print-color-adjust: exact; print-color-adjust: exact; }',
        'body { display: block !important; margin: 0; }',
        ('pre { white-space: pre-wrap; word-break: break-word; margin: 0; padding: %s; -webkit-box-decoration-break: clone; box-decoration-break: clone; font-size: %s; line-height: %s; }'):format(
            o.page_margin,
            o.font_size,
            o.line_height
        ),
    }
    if o.background then table.insert(css, ('body { background-color: %s; }'):format(o.background)) end
    -- One line: writefile() turns a newline inside a list item into a NUL byte,
    -- which breaks every rule after the first.
    return table.concat(css, ' ')
end

local HIDDEN_LINE = 'TOPDF-HIDDEN-LINE'
local hidden_ns = vim.api.nvim_create_namespace('tohtmlpdf_hidden')

-- TOhtml has two gaps that smart-tables runs into: it prints `conceal_lines` rows
-- as normal text, and it does not escape `virt_lines`, so `<field>` would vanish.
-- Tag the hidden rows for drop_hidden_lines() and escape the virtual lines.
local function prepare_virtual_tables(buf)
    for _, ns in pairs(vim.api.nvim_get_namespaces()) do
        for _, mark in ipairs(vim.api.nvim_buf_get_extmarks(buf, ns, 0, -1, { details = true })) do
            local id, row, col, details = unpack(mark)
            if details.conceal_lines then
                vim.api.nvim_buf_set_extmark(buf, hidden_ns, row, 0, {
                    virt_text = { { HIDDEN_LINE } },
                    virt_text_pos = 'inline',
                })
            end
            if details.virt_lines then
                local escaped = vim.deepcopy(details.virt_lines)
                for _, line in ipairs(escaped) do
                    for _, chunk in ipairs(line) do
                        chunk[1] = chunk[1]:gsub('&', '&amp;'):gsub('<', '&lt;'):gsub('>', '&gt;')
                    end
                end
                vim.api.nvim_buf_set_extmark(buf, ns, row, col, {
                    id = id,
                    virt_lines = escaped,
                    virt_lines_above = details.virt_lines_above,
                })
            end
        end
    end
end

-- A dropped row can open or close a highlight that spans rows, so keep its tags.
local function drop_hidden_lines(html)
    local kept, tags = {}, ''
    for _, line in ipairs(html) do
        if line:find(HIDDEN_LINE, 1, true) then
            for tag in line:gmatch('</?span[^>]*>') do
                tags = tags .. tag
            end
        else
            table.insert(kept, tags .. line)
            tags = ''
        end
    end
    return kept
end

-- Redraw markdown tables at page width for the length of fn(), then put them back.
local function with_page_tables(buf, win, columns, fn)
    local attached, state = pcall(require, 'markview.state')
    local fitted, tables = pcall(require, 'markview-smart-tables')
    if not (attached and fitted and state.buf_attached(buf)) then return fn() end

    local actions = require('markview.actions')
    local wrap_width, wrap = tables.config.wrap_width, vim.wo[win].wrap
    tables.config.wrap_width = columns
    vim.wo[win].wrap = true

    local ok, res = pcall(function()
        actions.render(buf)
        prepare_virtual_tables(buf)
        return fn()
    end)

    tables.config.wrap_width = wrap_width
    vim.wo[win].wrap = wrap
    vim.api.nvim_buf_clear_namespace(buf, hidden_ns, 0, -1)
    actions.render(buf)

    if not ok then error(res, 0) end
    return res
end

--- @param args table|nil { bufnr, out, open, range = { first, last }, on_done = fn(out), ... }
function M.export(args)
    args = args or {}
    local o = vim.tbl_extend('force', M.opts, args)
    -- Resolve 0 now: bufwinid(0) means the alternate buffer, not the current one.
    local buf = args.bufnr or 0
    if buf == 0 then buf = vim.api.nvim_get_current_buf() end

    local browser = find_browser()
    if not browser then
        vim.notify('ToPdf: need one of ' .. table.concat(BROWSERS, ', ') .. ' on $PATH', vim.log.levels.ERROR)
        return
    end

    local out = o.out
    if not out or out == '' then
        local name = vim.api.nvim_buf_get_name(buf)
        if name == '' then
            vim.notify('ToPdf: buffer has no file name, pass an output path', vim.log.levels.ERROR)
            return
        end
        out = vim.fn.fnamemodify(name, ':r') .. '.pdf'
    end
    out = vim.fn.fnamemodify(vim.fn.expand(out), ':p')

    vim.cmd.packadd('nvim.tohtml')

    -- Light variants also flip 'background', so both have to be put back, and
    -- 'background' first: themes with an auto variant pick from it.
    -- Light variants also flip 'background', so both have to be put back, and
    -- 'background' first: themes with an auto variant pick from it.
    local restore
    if o.colorscheme and o.colorscheme ~= M._current then
        restore = { name = M._current, background = vim.o.background }
        M._switching = true
        local switched = pcall(vim.cmd.colorscheme, o.colorscheme)
        if not switched then
            M._switching = false
            vim.notify('ToPdf: unknown colorscheme ' .. o.colorscheme, vim.log.levels.ERROR)
            return
        end
        vim.cmd.redraw()
    end

    -- Noice draws the search count in the buffer, and TOhtml would print it.
    local noice_ns = vim.api.nvim_get_namespaces().noice
    if noice_ns then vim.api.nvim_buf_clear_namespace(buf, noice_ns, 0, -1) end

    local win = vim.fn.bufwinid(buf)
    local ok, html = pcall(
        with_page_tables,
        buf,
        win,
        o.table_columns,
        function() return drop_hidden_lines(require('tohtml').tohtml(win, { range = o.range })) end
    )

    if restore then
        vim.o.background = restore.background
        if restore.name then pcall(vim.cmd.colorscheme, restore.name) end
        vim.o.background = restore.background
        M._switching = false
    end

    if not ok or type(html) ~= 'table' then
        vim.notify('ToPdf: TOhtml failed: ' .. tostring(html), vim.log.levels.ERROR)
        return
    end

    -- Splice our print rules in just before the generated stylesheet closes.
    local injected = false
    for i, line in ipairs(html) do
        if line:find('</style>', 1, true) then
            html[i] = print_css(o) .. ' ' .. line
            injected = true
            break
        end
    end
    if not injected then
        vim.notify('ToPdf: no <style> block in TOhtml output', vim.log.levels.ERROR)
        return
    end

    local tmp = vim.fn.tempname() .. '.html'
    vim.fn.writefile(html, tmp)

    vim.notify('ToPdf: rendering ' .. vim.fn.fnamemodify(out, ':t') .. ' ...')
    vim.system({
        browser,
        '--headless',
        '--disable-gpu',
        '--no-sandbox',
        '--no-pdf-header-footer',
        '--print-to-pdf=' .. out,
        'file://' .. tmp,
    }, { text = true }, function(res)
        vim.schedule(function()
            os.remove(tmp)
            if res.code ~= 0 or vim.fn.filereadable(out) == 0 then
                vim.notify('ToPdf: failed\n' .. (res.stderr or ''), vim.log.levels.ERROR)
                return
            end
            if o.on_done then return o.on_done(out) end
            vim.notify('ToPdf: wrote ' .. out)
            if o.open then vim.system({ 'xdg-open', out }, { detach = true }) end
        end)
    end)
end

vim.api.nvim_create_user_command('ToPdf', function(cmd) M.export({ out = cmd.args, open = not cmd.bang }) end, {
    nargs = '?',
    bang = true,
    complete = 'file',
    desc = 'Export buffer to PDF as it looks on screen (TOhtml + Chromium)',
})

-- Selected lines as { first, last }, leaving visual mode; nil in normal mode.
local function selected_range()
    if vim.fn.mode() == 'n' then return end
    local first, last = vim.fn.line('v'), vim.fn.line('.')
    vim.cmd.normal({ '\27', bang = true })
    return { math.min(first, last), math.max(first, last) }
end

-- Join the pages, trim to the text, put an even border back, copy.
local COPY_IMAGE = [[
cd "$1" && pdftoppm -r 200 -png shot.pdf page &&
magick page-*.png -append -bordercolor '%[pixel:p{0,0}]' -trim +repage -border 40 shot.png &&
wl-copy --type image/png < shot.png > /dev/null 2>&1
]]

--- @param range integer[]|nil { first, last }, whole buffer when nil
function M.copy_image(range)
    local dir = vim.fn.tempname()
    vim.fn.mkdir(dir, 'p')
    local count = range and range[2] - range[1] + 1 or vim.api.nvim_buf_line_count(0)
    M.export({
        out = dir .. '/shot.pdf',
        range = range,
        -- One tall page, so the image has no page gaps. 5000mm is about the PDF limit.
        -- shortcut: 8mm a line, heavily wrapped or 600+ line files can spill to a page with a gap.
        page_size = ('210mm %dmm'):format(math.min(5000, 40 + count * 8)),
        on_done = function()
            vim.system({ 'sh', '-c', COPY_IMAGE, 'sh', dir }, { text = true }, function(res)
                vim.schedule(function()
                    vim.fn.delete(dir, 'rf')
                    if res.code ~= 0 then
                        vim.notify('Screenshot: copy failed\n' .. (res.stderr or ''), vim.log.levels.ERROR)
                        return
                    end
                    vim.notify('Screenshot: image copied to clipboard')
                end)
            end)
        end,
    })
end

vim.keymap.set({ 'n', 'x' }, '<leader>cs', function()
    local name = vim.fn.expand('%:t:r')
    M.export({
        out = '/tmp/' .. (name ~= '' and name or 'untitled') .. '-screenshot.pdf',
        range = selected_range(),
    })
end, { desc = 'Screenshot PDF (temp preview in /tmp)' })

vim.keymap.set(
    { 'n', 'x' },
    '<leader>ci',
    function() M.copy_image(selected_range()) end,
    { desc = 'Screenshot image to clipboard' }
)

vim.api.nvim_create_user_command(
    'ToPdfLight',
    function(cmd)
        M.export({
            out = cmd.args,
            open = not cmd.bang,
            colorscheme = 'rose-pine-dawn',
            background = '#faf4ed',
        })
    end,
    {
        nargs = '?',
        bang = true,
        complete = 'file',
        desc = 'Same as :ToPdf but on a light theme, for paper',
    }
)

return M
