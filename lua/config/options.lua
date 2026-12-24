local sysname = vim.uv.os_uname().sysname
local os = sysname:match('Windows') and 'Windows' or sysname:match('Linux') and 'Linux' or sysname
local is_windows = os == 'Windows'

vim.g.os = os
vim.g.is_windows = is_windows
vim.g.path_delimiter = is_windows and ';' or ':'
vim.g.path_separator = is_windows and '\\' or '/'

vim.g.mapleader = ' '
vim.g.maplocalleader = ' '

--[[ Editing ]]
-- vim.o.autochdir = true
vim.o.clipboard = 'unnamedplus'
vim.o.completeopt = 'menuone,noselect'
vim.o.mouse = 'a'
vim.o.shiftwidth = 4
vim.o.timeoutlen = 300
vim.o.ttimeoutlen = 10
vim.o.updatetime = 250

--[[ Search ]]
vim.o.ignorecase = true
vim.o.smartcase = true
vim.o.hlsearch = false -- turned on while searching, see autocmds.lua

--[[ Files ]]
vim.o.backup = false
vim.o.swapfile = false
vim.o.undofile = true

--[[ Display ]]
vim.o.breakindent = true
vim.o.breakindentopt = 'list:-1' -- wrapped list text lines up after the bullet ('formatlistpat')
vim.o.linebreak = true -- wrap at word boundaries, not mid-word
vim.o.conceallevel = 1
vim.o.cursorline = true
vim.o.fillchars = 'eob: ,fold: '
vim.o.laststatus = 3
vim.o.number = true
vim.o.numberwidth = 4
vim.o.signcolumn = 'yes'
vim.o.splitright = true
-- No gutter in kitty scrollback, so text lines up with the terminal
if vim.env.KITTY_SCROLLBACK_NVIM ~= 'true' then vim.o.statuscolumn = ' %s %l   ' end
vim.o.termguicolors = true
vim.o.title = true
vim.o.wrap = false
vim.opt.shortmess:append('I')

--[[ Folding: treesitter, or LSP where the server offers it (autocmds.lua) ]]
vim.o.foldcolumn = '0'
vim.o.foldenable = true
vim.o.foldexpr = 'v:lua.vim.treesitter.foldexpr()'
vim.o.foldtext = '' -- keep the folded line highlighted
vim.o.foldlevel = 99
vim.o.foldlevelstart = 99
vim.o.foldmethod = 'expr'

--[[ Diagnostics: small gutter icons instead of E/W/I/H letters ]]
vim.diagnostic.config({
    signs = {
        text = {
            [vim.diagnostic.severity.ERROR] = '\u{f057}', -- circle-x
            [vim.diagnostic.severity.WARN] = '\u{f071}', -- triangle
            [vim.diagnostic.severity.INFO] = '\u{f05a}', -- info circle
            [vim.diagnostic.severity.HINT] = '\u{f0eb}', -- lightbulb
        },
    },
    severity_sort = true,
})

--[[ Windows shell ]]
if is_windows then
    vim.o.shell = 'pwsh'
    vim.o.shellcmdflag = '-NoLogo -NoProfile -ExecutionPolicy RemoteSigned -Command'
    vim.o.shellquote = ''
    vim.o.shellxquote = ''
end
