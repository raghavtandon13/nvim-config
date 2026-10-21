-- Keymaps that belong to one plugin live in that plugin's spec, under `keys`.
-- This file holds the rest: core editing, buffers/windows, LSP, diagnostics,
-- toggles. Leader groups are named in plugins/ui.lua (which-key).
local map = vim.keymap.set

--[[ Editing ]]
map('n', '<C-s>', '<cmd>w<CR>', { desc = 'Save' })
map('n', '<C-a>', 'gg<S-v><S-g>', { desc = 'Select all' })
map('n', 'c', '"_c', { desc = 'Change without yanking' })
map('n', 'd', '"_d', { desc = 'Delete without yanking' })
map('n', 'j', "v:count == 0 ? 'gj' : 'j'", { expr = true, silent = true })
map('n', 'k', "v:count == 0 ? 'gk' : 'k'", { expr = true, silent = true })
map('v', '<leader>y', ':ConvertJSON<CR>', { silent = true, desc = 'Convert JS object to JSON' })

-- Macro in register l: with a word yanked, `@l` adds console.log('word:', word) below
local esc = vim.api.nvim_replace_termcodes('<Esc>', true, true, true)
vim.fn.setreg('l', "yoconsole.log('" .. esc .. 'pa:' .. esc .. 'la, ' .. esc .. 'pl')

--[[ Buffers and windows (moving between splits: smart-splits in plugins/editor.lua) ]]
map('n', '<C-\\>', '<C-w>p', { desc = 'Previous window' })
map('n', '<C-Left>', '<cmd>bprevious<CR>', { desc = 'Previous buffer' })
map('n', '<C-Right>', '<cmd>bnext<CR>', { desc = 'Next buffer' })
map('n', '<leader>bb', '<cmd>bd<CR>', { desc = 'Close buffer' })

--[[ LSP ]]
map('n', 'gd', function() Snacks.picker.lsp_definitions() end, { desc = 'Goto definition' })
map('n', 'gD', vim.lsp.buf.declaration, { desc = 'Goto declaration' })
map('n', 'gI', function() Snacks.picker.lsp_implementations() end, { desc = 'Goto implementation' })
map('n', 'gr', function() Snacks.picker.lsp_references() end, { desc = 'Goto references' })
map('n', '<leader>D', function() Snacks.picker.lsp_type_definitions() end, { desc = 'Type definition' })
map(
    'n',
    '<leader>ca',
    function() vim.lsp.buf.code_action({ context = { only = { 'quickfix', 'refactor', 'source' } } }) end,
    { desc = 'Code action' }
)

--[[ Diagnostics ([d and ]d are Neovim defaults) ]]
map('n', '<leader>dy', function()
    local diags = vim.diagnostic.get(0, { lnum = vim.api.nvim_win_get_cursor(0)[1] - 1 })
    if #diags == 0 then return vim.notify('No diagnostics on this line', vim.log.levels.WARN) end
    vim.fn.setreg('+', diags[1].message)
    vim.notify('Copied diagnostic message.')
end, { desc = 'Copy diagnostic message' })

--[[ Toggles (<leader>t) ]]
map(
    'n',
    '<leader>tc',
    function() vim.wo.conceallevel = vim.wo.conceallevel == 0 and 2 or 0 end,
    { desc = 'Toggle conceal' }
)
map(
    'n',
    '<leader>th',
    function() vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled()) end,
    { desc = 'Toggle inlay hints' }
)
map('n', '<leader>tl', function() vim.wo.number = not vim.wo.number end, { desc = 'Toggle line numbers' })
