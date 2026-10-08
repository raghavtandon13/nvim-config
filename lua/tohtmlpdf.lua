--[[ Export the current buffer to PDF exactly as it looks in the editor.

Uses Neovim's built-in :TOhtml (the `nvim.tohtml` opt package) to snapshot the
buffer with its real highlights -- colorscheme, treesitter, markview conceal and
all -- then prints that HTML with headless Chromium.

This is a visual copy of the screen, not a typeset document. For a clean,
paper-friendly PDF of a markdown file use md-pdf.nvim (<leader>,) instead.

    :ToPdf              -> <file>.pdf next to the buffer
    :ToPdf out.pdf      -> explicit path
    :ToPdf! ...         -> write the PDF but do not open it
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
    line_height = '1.35',
    page_size = 'A4',
    page_margin = '10mm',
    -- Chromium keeps the editor background; set a colour here to override it.
    background = nil,
    -- Render under a different colorscheme, then restore. Dark themes flood the
    -- page with toner, so `:ToPdfLight` uses this to swap in a light variant.
    colorscheme = nil,
    open = true,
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
        ('@page { size: %s; margin: %s; }'):format(o.page_size, o.page_margin),
        'html, body { -webkit-print-color-adjust: exact; print-color-adjust: exact; }',
        'body { display: block !important; margin: 0; }',
        ('pre { white-space: pre-wrap; word-break: break-word; margin: 0; font-size: %s; line-height: %s; }'):format(
            o.font_size,
            o.line_height
        ),
    }
    if o.background then
        table.insert(css, ('body { background-color: %s; }'):format(o.background))
    end
    return table.concat(css, '\n')
end

--- @param args table|nil { bufnr, out, open, ... }
function M.export(args)
    args = args or {}
    local o = vim.tbl_extend('force', M.opts, args)
    -- Resolve 0 now: bufwinid(0) means the alternate buffer, not the current one.
    local buf = args.bufnr or 0
    if buf == 0 then buf = vim.api.nvim_get_current_buf() end

    local browser = find_browser()
    if not browser then
        vim.notify(
            'ToPdf: need one of ' .. table.concat(BROWSERS, ', ') .. ' on $PATH',
            vim.log.levels.ERROR
        )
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

    local ok, html = pcall(function() return require('tohtml').tohtml(vim.fn.bufwinid(buf)) end)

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
            html[i] = print_css(o) .. '\n' .. line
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
                vim.notify(
                    'ToPdf: failed\n' .. (res.stderr or ''),
                    vim.log.levels.ERROR
                )
                return
            end
            vim.notify('ToPdf: wrote ' .. out)
            if o.open then
                vim.system({ 'xdg-open', out }, { detach = true })
            end
        end)
    end)
end

vim.api.nvim_create_user_command('ToPdf', function(cmd)
    M.export({ out = cmd.args, open = not cmd.bang })
end, {
    nargs = '?',
    bang = true,
    complete = 'file',
    desc = 'Export buffer to PDF as it looks on screen (TOhtml + Chromium)',
})

vim.api.nvim_create_user_command('ToPdfLight', function(cmd)
    M.export({
        out = cmd.args,
        open = not cmd.bang,
        colorscheme = 'rose-pine-dawn',
        background = '#faf4ed',
    })
end, {
    nargs = '?',
    bang = true,
    complete = 'file',
    desc = 'Same as :ToPdf but on a light theme, for paper',
})

return M
