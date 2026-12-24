-- Sourced directly: Neovim ignores :colorscheme called from inside a colors file.
vim.o.background = 'light'
vim.g.gruvbox_material_transparent_background = 0
vim.cmd.runtime('colors/gruvbox-material.vim')
