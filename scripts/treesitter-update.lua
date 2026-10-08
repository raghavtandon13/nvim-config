-- Headless updater for treesitter parsers, run by topgrade.
-- nvim-treesitter is lazy-loaded (event = BufRead/BufNewFile), and the old
-- :TSUpdateSync command no longer exists on the main branch, so this force
-- loads the plugin and calls the async update() API, blocking until done.
require('lazy').load({ plugins = { 'nvim-treesitter' } })
local task = require('nvim-treesitter').update(nil, { summary = true })
local ok, err = pcall(function() task:wait(180000) end)
if not ok then print('treesitter update error/timeout: ' .. tostring(err)) end
print('Treesitter update finished')
vim.cmd('qa')
