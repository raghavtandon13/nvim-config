vim.keymap.set('n', '<C-\\>', require('smart-splits').move_cursor_previous, {
    silent = true,
    desc = 'Move to Previous Window',
})
vim.keymap.set('n', '<C-h>', require('smart-splits').move_cursor_left, {
    silent = true,
    desc = 'Move Cursor Left',
})
vim.keymap.set('n', '<C-j>', require('smart-splits').move_cursor_down, {
    silent = true,
    desc = 'Move Cursor Down',
})
vim.keymap.set('n', '<C-k>', require('smart-splits').move_cursor_up, {
    silent = true,
    desc = 'Move Cursor Up',
})
vim.keymap.set('n', '<C-l>', require('smart-splits').move_cursor_right, {
    silent = true,
    desc = 'Move Cursor Right',
})
vim.keymap.set('n', '<C-w>down', '<C-w>j', {
    silent = true,
    desc = 'Focus Window Down',
})
vim.keymap.set('n', '<C-w>left', '<C-w>h', {
    silent = true,
    desc = 'Focus Window Left',
})
vim.keymap.set('n', '<C-w>right', '<C-w>l', {
    silent = true,
    desc = 'Focus Window Right',
})
vim.keymap.set('n', '<C-w>up', '<C-w>k', {
    silent = true,
    desc = 'Focus Window Up',
})
vim.keymap.set('n', '<c-left>', ':bNext<CR>', {
    silent = true,
    desc = 'Next Buffer',
})
vim.keymap.set('n', '<c-right>', ':bnext<CR>', {
    silent = true,
    desc = 'Previous Buffer',
})
vim.keymap.set('n', '<leader>bb', ':bd<CR>', {
    silent = true,
    desc = 'Close Buffer',
})
vim.keymap.set('n', '<leader>ba', ':CloseOtherBuffers<CR>', {
    silent = true,
    desc = 'Close Buffer',
})
vim.keymap.set('n', '<leader>bh', require('smart-splits').swap_buf_left, {
    silent = true,
    desc = 'Swap Buffer Left',
})
vim.keymap.set('n', '<leader>bj', require('smart-splits').swap_buf_down, {
    silent = true,
    desc = 'Swap Buffer Down',
})
vim.keymap.set('n', '<leader>bk', require('smart-splits').swap_buf_up, {
    silent = true,
    desc = 'Swap Buffer Up',
})
vim.keymap.set('n', '<leader>bl', require('smart-splits').swap_buf_right, {
    silent = true,
    desc = 'Swap Buffer Right',
})
vim.keymap.set('n', '<C-s>', ':w<CR>', {
    silent = true,
    desc = 'Save',
})
vim.keymap.set('n', '<leader>e', ':lua require("oil").open_float(vim.fn.expand("%:h"))<CR>', {
    silent = true,
    desc = 'File Explorer',
})
vim.keymap.set('n', '<leader>t', ':Todo<CR>', {
    silent = true,
    desc = 'TODOs',
})
-- Window Navigation
vim.keymap.set(
    'n',
    '<leader>ca',
    ":lua vim.lsp.buf.code_action { context = { only = { 'quickfix', 'refactor', 'source' } } }<CR>",
    {
        desc = '[C]ode [A]ction',
    }
)
vim.keymap.set('n', '<leader>rn', ':IncRename ', {
    desc = '[R]e[n]ame',
})
vim.keymap.set('n', '<leader>D', ':lua Snacks.picker.lsp_type_definitions()<CR>', {
    desc = 'Type [D]efinition',
})
vim.keymap.set('n', 'gd', ':lua Snacks.picker.lsp_definitions()<CR>', {
    desc = '[G]oto [D]efinition',
})
vim.keymap.set('n', 'gD', vim.lsp.buf.declaration, {
    desc = '[G]oto [D]eclaration',
})
vim.keymap.set('n', 'gI', ':lua Snacks.picker.lsp_implementations()<CR>', {
    desc = '[G]oto [I]mplementation',
})
vim.keymap.set('n', 'gr', ':lua Snacks.picker.lsp_references()<CR>', {
    desc = '[G]oto [R]eferences',
})
vim.keymap.set('n', '[d', '<cmd>lua vim.diagnostic.goto_prev({ float = false })<cr>', {
    silent = true,
    desc = 'Go to previous diagnostic message',
})
vim.keymap.set('n', ']d', '<cmd>lua vim.diagnostic.goto_next({ float = false })<cr>', {
    silent = true,
    desc = 'Go to next diagnostic message',
})
vim.keymap.set('n', '<C-a>', 'gg<S-v><S-g>', {
    silent = true,
    desc = 'Visual Select All',
})
vim.keymap.set('n', '<leader>cm', function()
    vim.api.nvim_put({
        '',
    }, 'c', true, true)
end, {
    desc = "Insert ''",
})
vim.keymap.set('n', '<leader>tc', ':lua vim.opt.conceallevel = vim.opt.conceallevel:get() == 0 and 2 or 0<CR>', {
    silent = true,
    desc = 'Toggle Code Conceal',
})
vim.keymap.set('n', '<leader>th', ':InlayHintsToggle<CR>', {
    silent = true,
    desc = 'Toggle Inline Hints',
})
vim.keymap.set('n', '<Leader>tl', ':lua vim.wo.number = not vim.wo.number<CR>', {
    noremap = true,
    silent = true,
    desc = 'Toggle Number Line',
})
vim.keymap.set('n', '<leader>tt', ':Trouble diagnostics toggle<CR>', {
    silent = true,
    desc = 'Toggle Trouble',
})
vim.keymap.set('n', 'c', '"_c', {
    noremap = true,
    silent = true,
})
vim.keymap.set('n', 'd', '"_d', {
    noremap = true,
    silent = true,
})
vim.keymap.set('n', 'j', "v:count == 0 ? 'gj' : 'j'", {
    silent = true,
    expr = true,
})
vim.keymap.set('n', 'k', "v:count == 0 ? 'gk' : 'k'", {
    silent = true,
    expr = true,
})
vim.keymap.set('n', '<leader>dd', ':DBUIToggle<CR>', {
    silent = true,
    desc = 'Debug UI',
})
vim.keymap.set('n', '<leader>gl', ':lua Snacks.lazygit()<CR>', {
    silent = true,
    desc = 'Open Lazygit',
})
vim.keymap.set('n', '<leader>aa', ':CodeCompanionChat<CR>', {
    silent = true,
    desc = 'AI Chat',
})
vim.keymap.set('n', '<leader>mt', ':TailwindSort<CR>', {
    silent = true,
    desc = 'Sort Tailwind Classes',
})
vim.keymap.set('n', '<leader>n', ':NoiceAll<CR>', {
    silent = true,
    desc = 'Noice: for msgs',
})
vim.keymap.set('n', '<M-,>', require('smart-splits').resize_left, {
    silent = true,
    desc = 'Resize Split Left',
})
vim.keymap.set('n', '<M-.>', require('smart-splits').resize_right, {
    silent = true,
    desc = 'Resize Split Right',
})
vim.keymap.set('n', '<M-/>', require('smart-splits').resize_down, {
    silent = true,
    desc = 'Resize Split Down',
})
vim.keymap.set('n', '<M-;>', require('smart-splits').resize_up, {
    silent = true,
    desc = 'Resize Split Up',
})
-- Folding
vim.keymap.set('n', 'zM', require('ufo').closeAllFolds)
vim.keymap.set('n', 'zR', require('ufo').openAllFolds)
vim.keymap.set('n', '<leader>te', '<cmd>lua toggle_diagnostics()<CR>', {
    silent = true,
    noremap = true,
    desc = 'Toggle Diagnostics ',
})
vim.keymap.set('v', '<Space>y', ':lua ConvertJSON()<CR>', {
    silent = true,
    noremap = true,
    desc = 'Convert JS to JSON',
})
vim.keymap.set('n', 'ga', ':lua MiniDiff.toggle_overlay()<CR>', {
    silent = true,
    noremap = true,
    desc = 'Toggle Diff Overlay (Apply All)',
})
--[[ Vertical Split default in :new  ]]
vim.api.nvim_create_user_command('New', 'vnew', {})
vim.cmd('cnoreabbrev new New')
vim.api.nvim_create_user_command('Hnew', 'new', {})
vim.cmd('cnoreabbrev hnew Hnew')
--[[ Opens Split Term and Runs Commands ]]
vim.api.nvim_create_user_command('Run', function(opts)
    local args = table.concat(opts.fargs, ' ')

    vim.cmd('vsplit | term ' .. args)
end, {
    nargs = '+',
})

--[[ Toggle Inline Diagnostics ]]
local diagnostics_active = true

function _G.toggle_diagnostics()
    diagnostics_active = not diagnostics_active

    vim.diagnostic.config({
        virtual_text = diagnostics_active,
    })
    print('Diagnostics ' .. (diagnostics_active and 'enabled' or 'disabled'))
end

vim.api.nvim_create_user_command('CloseOtherBuffers', function()
    local bufs = vim.api.nvim_list_bufs()
    local current_buf = vim.api.nvim_get_current_buf()

    for _, i in ipairs(bufs) do
        if i ~= current_buf then vim.api.nvim_buf_delete(i, {}) end
    end
end, {
    desc = 'Close all buffers except the current one',
})

function ConvertJSON()
    local start_line, start_col = unpack(vim.fn.getpos("'<"), 2, 3)
    local end_line, end_col = unpack(vim.fn.getpos("'>"), 2, 3)
    local range = string.format('%d,%d', start_line, end_line)

    vim.cmd(range .. 's/\\v(\\w+):/"\\1":/g')
    vim.cmd(range .. 's/\'/"/g')
end

--[[ HELPERS ]]
local function search_d_drive()
    require('snacks.picker').files({
        hidden = true,
        cwd = 'D:/',
        follow = true,
        ignored = true,
        exclude = {
            '$RECYCLE.BIN',
            '.bun',
            '.cache',
            '.expo',
            '.git',
            '.local',
            '.logseq',
            '.obsidian',
            '.pm2',
            '.prettierd',
            '.zsh',
            'CrashDumps',
            'Games',
            'go',
            'go-build',
            'gopls',
            'Microsoft',
            'Mongodb Compass',
            'node-gyp',
            'node_modules',
            'NoSQLBooster',
            'nvim-data',
            'obsidian',
            'Packages',
            'Postman',
            'powerlevel10k',
            'PowerShell',
            'Rainmeter',
            'raycast-x',
            'scoop',
            'Softdeluxe',
            'target',
            'Temp',
            'tlrc',
            'TV',
            'uv',
            'venv',
            'wezterm',
            'Windows',
            'WindowsPowerShell',
            'ZenProfile',
            'zig',
            'Edge Extension',
        },
    })
end

vim.api.nvim_create_user_command('FZF', search_d_drive, {})

local function find_root()
    return require('mini.misc').find_root(0, {
        '.git',
        'Makefile',
        '.root',
    }, function() return vim.fn.fnamemodify(vim.api.nvim_buf_get_name(0), ':h') end)
end

local function grep_project()
    local root = find_root()

    Snacks.picker.grep({
        cwd = root,
    })
end

local function search_files_project()
    local root = find_root()

    Snacks.picker.files({
        cwd = root,
    })
end

vim.keymap.set('n', '<leader>,', ':lua Snacks.picker.buffers()<CR>', {
    silent = true,
    desc = 'Search Open Buffers',
})
vim.keymap.set('n', '<leader>?', ':lua Snacks.picker.recent()<CR>', {
    silent = true,
    desc = 'Search Recent Files',
})
vim.keymap.set('n', '<leader>gs', ':lua Snacks.picker.git_status()<CR>', {
    silent = true,
    desc = 'Search Git Status',
})
vim.keymap.set('n', '<leader>s/', ':lua Snacks.picker.grep_buffers()<CR>', {
    silent = true,
    desc = 'Grep in Open Files',
})
vim.keymap.set('n', '<leader>sa', ':FZF<cr>', {
    silent = true,
    desc = 'Search All Files (D)',
})
vim.keymap.set('n', '<leader>sd', ':lua Snacks.picker.diagnostics()<CR>', {
    silent = true,
    desc = 'Search Diagnostics',
})
vim.keymap.set('n', '<leader>sh', ':lua Snacks.picker.help()<CR>', {
    silent = true,
    desc = 'Search Help',
})
vim.keymap.set('n', '<leader>sw', ':lua Snacks.picker.grep_word()<CR>', {
    silent = true,
    desc = 'Grep Word',
})
vim.keymap.set('n', '<leader>ss', ':lua Snacks.picker.pickers()<CR>', {
    silent = true,
    desc = 'Search Pickers',
})
vim.keymap.set('n', '<leader>so', ":lua Snacks.picker.files({cwd = 'D:/Notes'})<CR>", {
    silent = true,
    desc = 'Search Notes',
})
vim.keymap.set('n', '<leader>sg', grep_project, {
    silent = true,
    desc = 'Grep',
})
vim.keymap.set('n', '<leader><space>', search_files_project, {
    silent = true,
    desc = 'Search Files',
})
vim.keymap.set('n', '<leader>sn', ":lua Snacks.picker.files({cwd = vim.fn.stdpath('config')})<CR>", {
    silent = true,
    desc = 'Search Neovim Config',
})
vim.keymap.set('n', '<leader>dy', function()
    local line = vim.api.nvim_win_get_cursor(0)[1] - 1
    local diags = vim.diagnostic.get(0, {
        lnum = line,
    })

    if #diags == 0 then
        vim.notify('No diagnostics on this line', vim.log.levels.WARN)

        return
    end

    local msg = diags[1].message

    vim.fn.setreg('+', msg)
    vim.notify('Copied diagnostic message.')
end)
