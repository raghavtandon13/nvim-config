local sysname = vim.uv.os_uname().sysname
local is_windows = sysname:find("Windows") ~= nil

vim.opt.autochdir = true
vim.opt.breakindent = true
vim.opt.clipboard = "unnamedplus"
vim.opt.completeopt = { "menu", "menuone", "noselect" }
vim.opt.conceallevel = 1
vim.opt.cursorline = true
vim.opt.fillchars = { eob = " " }
vim.opt.foldcolumn = "0"
vim.opt.foldenable = true
vim.opt.foldexpr = "v:lua.vim.lsp.foldexpr()"
vim.opt.foldlevel = 99
vim.opt.foldlevelstart = 99
vim.opt.foldmethod = "expr"
vim.opt.hlsearch = false
vim.opt.ignorecase = true
vim.opt.laststatus = 3
vim.opt.mouse = "a"
vim.opt.number = true
vim.opt.numberwidth = 4
vim.opt.shortmess:append("I")
vim.opt.signcolumn = "yes"
vim.opt.smartcase = true
vim.opt.shiftwidth = 4
vim.opt.splitright = true
vim.opt.statuscolumn = " %s %l   "
vim.opt.swapfile = false
vim.opt.termguicolors = true
vim.opt.timeoutlen = 300
vim.opt.title = true
vim.opt.ttimeoutlen = 10
vim.opt.undofile = true
vim.opt.updatetime = 250
vim.opt.wrap = false

if is_windows then
  vim.opt.shell = "pwsh"
  vim.opt.shellcmdflag = "-NoLogo -NoProfile -ExecutionPolicy RemoteSigned -Command"
  vim.opt.shellquote = ""
  vim.opt.shellxquote = ""
end

vim.g.os = is_windows and "Windows" or sysname
vim.g.is_windows = is_windows
vim.g.path_delimiter = is_windows and ";" or ":"
vim.g.path_separator = is_windows and "\\" or "/"
