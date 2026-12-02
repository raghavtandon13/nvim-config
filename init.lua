-- Load order matters: options set the leader key, which must exist before
-- lazy.nvim reads any `keys` spec.
require('config.options')

--[[ lazy.nvim bootstrap ]]
local lazypath = vim.fn.stdpath('data') .. '/lazy/lazy.nvim'
if not vim.uv.fs_stat(lazypath) then
    vim.fn.system({
        'git',
        'clone',
        '--filter=blob:none',
        'https://github.com/folke/lazy.nvim.git',
        '--branch=stable',
        lazypath,
    })
end
vim.opt.runtimepath:prepend(lazypath)

require('lazy').setup({ { import = 'plugins' } }, {
    ui = { change_detection = { notify = false }, border = 'single' },
    performance = {
        rtp = {
            -- Built-in runtime plugins this config replaces or never uses
            disabled_plugins = {
                'editorconfig',
                'gzip',
                'man',
                'matchit',
                'netrwPlugin', -- oil.nvim is the file explorer
                'rplugin',
                'shada',
                'spellfile',
                'tarPlugin',
                'tutor',
                'zipPlugin',
            },
        },
    },
})

require('config.highlights')
require('config.autocmds')
require('config.commands')
require('config.keymaps')
require('config.tohtmlpdf')
require('config.todo')
require('config.mongo').setup()
