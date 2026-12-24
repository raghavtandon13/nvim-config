-- Sourced directly: Neovim ignores :colorscheme called from inside a colors file.
vim.o.background = 'dark'
vim.g.gruvbox_material_transparent_background = 1
vim.cmd.runtime('colors/gruvbox-material.vim')
