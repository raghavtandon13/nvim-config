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

autocmd('BufEnter', {
    desc = "cwd follows the current buffer's project root",
    callback = function(args)
        if vim.bo[args.buf].buftype ~= '' or vim.api.nvim_buf_get_name(args.buf) == '' then return end
        local root = util.project_root(args.buf)
        -- skips plugin buffers (oil://, fugitive://) and files whose folder doesn't exist yet
        if vim.fn.isdirectory(root) == 1 and root ~= vim.fn.getcwd() then vim.fn.chdir(root) end
    end,
})

autocmd('LspAttach', {
    desc = 'Fold with the language server when it can',
    callback = function(args)
        local client = vim.lsp.get_client_by_id(args.data.client_id)
        if not client or not client:supports_method('textDocument/foldingRange') then return end
        for _, win in ipairs(vim.fn.win_findbuf(args.buf)) do
            vim.wo[win][0].foldexpr = 'v:lua.vim.lsp.foldexpr()'
        end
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

-- The repo's own history is the style guide: the model copies it, these rules only fill gaps.
local commit_prompt = [[
Write the git commit message for the staged diff below. Everything you need is in this
input: you cannot run commands or call tools, so never ask to. Output ONLY the message:
no markdown, no code fences, no explanation.

Match the style of this repo's recent commits (shown first, under RECENT COMMITS). Copy
their subject format, prefixes, tone, length and how often they carry a body.

If the history shows no clear style, use:
- Subject: "<Area>: <what is true now>". Area is the feature, page or module as a reader
  would name it. Describe the result, not the edit ("Lead upload: the list no longer shows
  who uploaded" not "Remove uploadedBy column"). Plain words; name a field or file only if
  a reader needs it to find the change. No trailing full stop. Up to about 100 characters.
- Body only when the subject cannot carry it: blank line, wrapped at 100 columns, short
  paragraphs saying why, what stays unchanged, and which fixtures were regenerated.

Always:
- Use only facts visible in the diff. Never invent numbers, dates or results.
- No Co-Authored-By or "Generated with" trailer, no emoji, no feat:/fix:/chore: prefix
  unless the history uses them.
]]

autocmd('FileType', {
    desc = 'Claude writes the commit message',
    pattern = 'gitcommit',
    callback = function(args)
        vim.keymap.set('n', '<leader>gm', function()
            local diff = vim.system({ 'git', 'diff', '--cached' }, { text = true }):wait().stdout
            if diff == '' then return vim.notify('Nothing staged') end
            local log = vim.system({ 'git', 'log', '-40', '--format=%s' }, { text = true }):wait().stdout
            local bodies = vim.system({ 'git', 'log', '-5', '--format=%B%n-----' }, { text = true }):wait().stdout
            local input = 'RECENT COMMITS (subjects):\n' .. log .. '\nRECENT COMMITS (full, newest 5):\n' .. bodies
                .. '\nSTAGED DIFF:\n' .. diff
            vim.notify('Writing...')
            vim.system(
                {
                    'claude',
                    '-p',
                    '--safe-mode',
                    '--no-session-persistence',
                    '--tools',
                    '',
                    '--model',
                    'haiku',
                    commit_prompt,
                },
                { stdin = input, text = true, timeout = 60000 },
                vim.schedule_wrap(function(res)
                    if res.code ~= 0 then
                        return vim.notify('claude failed: ' .. res.stdout .. res.stderr, vim.log.levels.ERROR)
                    end
                    if not vim.api.nvim_buf_is_valid(args.buf) then return end
                    vim.api.nvim_buf_set_lines(args.buf, 0, 0, false, vim.split(vim.trim(res.stdout), '\n'))
                end)
            )
        end, { buffer = args.buf, desc = 'Claude commit message' })
    end,
})
