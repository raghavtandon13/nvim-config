local util = require('config.util')
local group = vim.api.nvim_create_augroup('config_autocmds', { clear = true })
local function autocmd(event, opts)
    opts.group = group
    vim.api.nvim_create_autocmd(event, opts)
end

--[[ Editing ]]

autocmd('TextYankPost', {
    desc = 'Flash yanked text',
    pattern = { '*.lua', '*.md', '*.ts', '*.js', '*.py', '*.go', '*.rs', '*.cpp', '*.c' },
    callback = function() vim.hl.on_yank() end,
})

-- Turn search highlighting on only while searching
vim.on_key(function(char)
    if vim.fn.mode() ~= 'n' then return end
    local searching = vim.tbl_contains({ '<CR>', 'n', 'N', '*', '#', '?', '/' }, vim.fn.keytrans(char))
    if vim.o.hlsearch ~= searching then vim.o.hlsearch = searching end
end, vim.api.nvim_create_namespace('auto_hlsearch'))

autocmd('BufEnter', {
    desc = 'Window title is the project name',
    callback = function(args)
        vim.o.titlestring = vim.bo[args.buf].buftype == '' and util.project_name(args.buf) or 'nvim'
    end,
})

--[[ Filetypes ]]

local tablewrap = require('config.tablewrap') -- loaded now: it patches the markdown parse before any file opens
autocmd({ 'BufWinEnter', 'TextChanged', 'TextChangedI', 'InsertEnter', 'InsertLeave', 'CursorMovedI' }, {
    desc = 'Box-drawing skin over grid tables (config/tablewrap.lua)',
    pattern = '*.md',
    callback = function(args) tablewrap.skin(args.buf) end,
})

autocmd('FileType', {
    desc = 'No diagnostics in prose and help buffers',
    pattern = { 'help', 'man', 'gitcommit', 'markdown', 'text' },
    callback = function(args) vim.diagnostic.enable(false, { bufnr = args.buf }) end,
})

autocmd('FileType', {
    desc = 'gq formats JSON with jq',
    pattern = 'json',
    callback = function() vim.bo.formatprg = 'jq' end,
})

autocmd('FileType', {
    desc = ':make type-checks the project',
    pattern = 'typescript',
    callback = function()
        vim.bo.makeprg = vim.g.is_windows and 'powershell -Command "npx tsc --noEmit | Out-String"'
            or 'npx tsc --noEmit'
        vim.bo.errorformat = '%f %#(%l\\,%c): %m'
    end,
})

autocmd({ 'BufRead', 'BufNewFile' }, {
    desc = 'Bun projects allow comments in package.json',
    pattern = 'package.json',
    callback = function()
        for _, file in ipairs({ 'bun.lockb', 'bun.lock', 'bunfig.toml' }) do
            if vim.fn.filereadable(file) == 1 then
                vim.bo.filetype = 'jsonc'
                return
            end
        end
    end,
})

autocmd({ 'BufRead', 'BufNewFile' }, {
    desc = 'A "##noNvimGit" marker in the first 5 lines hides git signs and status',
    callback = function(args)
        for _, line in ipairs(vim.api.nvim_buf_get_lines(args.buf, 0, 5, false)) do
            if line:match('##noNvimGit') then
                vim.b.gitsigns_disable = true
                vim.b.no_lualine_git = true
                return
            end
        end
    end,
})

autocmd('FileType', {
    desc = 'Claude writes the commit message',
    pattern = 'gitcommit',
    callback = function(args)
        vim.keymap.set('n', '<leader>gm', function()
            local diff = vim.system({ 'git', 'diff', '--cached' }, { text = true }):wait().stdout
            if diff == '' then return vim.notify('Nothing staged') end
            vim.notify('Claude is writing...')
            vim.system({
                'claude', '-p', '--safe-mode', '--no-session-persistence', '--tools', '', '--model', 'haiku',
                'Write a concise git commit message for this diff. Output ONLY the commit message, no markdown or explanation.',
            }, { stdin = diff, text = true, timeout = 60000 }, vim.schedule_wrap(function(res)
                if res.code ~= 0 then return vim.notify('claude failed: ' .. res.stdout .. res.stderr, vim.log.levels.ERROR) end
                if not vim.api.nvim_buf_is_valid(args.buf) then return end
                vim.api.nvim_buf_set_lines(args.buf, 0, 0, false, vim.split(vim.trim(res.stdout), '\n'))
            end))
        end, { buffer = args.buf, desc = 'Claude commit message' })
    end,
})
