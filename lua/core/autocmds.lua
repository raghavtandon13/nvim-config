local pack = require("core.pack")
local util = require("core.util")

local augroup = function(name)
  return vim.api.nvim_create_augroup("core_" .. name, { clear = true })
end

vim.api.nvim_create_autocmd("TextYankPost", {
  group = augroup("yank"),
  callback = function()
    vim.highlight.on_yank()
  end,
})

vim.api.nvim_create_autocmd("FileType", {
  group = augroup("json_format"),
  pattern = "json",
  callback = function()
    vim.opt_local.formatprg = "jq"
  end,
})

vim.api.nvim_create_autocmd("FileType", {
  group = augroup("markdown"),
  pattern = "markdown",
  callback = function()
    vim.opt_local.cursorline = false
  end,
})

vim.on_key(function(char)
  if vim.fn.mode() ~= "n" then
    return
  end

  local should_enable = vim.tbl_contains({ "<CR>", "*", "#", "/", "?", "n", "N" }, vim.fn.keytrans(char))
  if vim.opt.hlsearch:get() ~= should_enable then
    vim.opt.hlsearch = should_enable
  end
end, vim.api.nvim_create_namespace("auto_hlsearch"))

vim.api.nvim_create_autocmd("User", {
  group = augroup("lualine_refresh"),
  pattern = "LspProgressStatusUpdated",
  callback = function()
    local ok, lualine = pcall(require, "lualine")
    if ok then
      lualine.refresh()
    end
  end,
})

vim.api.nvim_create_autocmd("FileType", {
  group = augroup("typescript_makeprg"),
  pattern = "typescript",
  callback = function()
    vim.opt_local.makeprg = 'powershell -Command "npx tsc --noEmit | Out-String"'
    vim.opt_local.errorformat = "%f %#(%l\\,%c): %m"
  end,
})

local esc = vim.api.nvim_replace_termcodes("<Esc>", true, true, true)
vim.fn.setreg("l", "yoconsole.log('" .. esc .. "pa:" .. esc .. "la, " .. esc .. "pl")

vim.api.nvim_create_autocmd("BufEnter", {
  group = augroup("titlestring"),
  callback = function()
    vim.opt.titlestring = util.root_name()
  end,
})

vim.api.nvim_create_autocmd("FileType", {
  group = augroup("diagnostic_disable"),
  pattern = { "gitcommit", "help", "man", "markdown", "text" },
  callback = function(args)
    vim.diagnostic.enable(false, { bufnr = args.buf })
  end,
})

vim.api.nvim_create_autocmd({ "BufReadPost", "BufNewFile" }, {
  group = augroup("gitsigns_guard"),
  callback = function(args)
    local lines = vim.api.nvim_buf_get_lines(args.buf, 0, 5, false)
    for _, line in ipairs(lines) do
      if line:match("##noNvimGit") then
        vim.b[args.buf].gitsigns_disable = true
        return
      end
    end
  end,
})

vim.api.nvim_create_autocmd("BufWritePost", {
  group = augroup("lint"),
  callback = function()
    if not pack.has("nvim-lint") then
      pack.load("nvim-lint")
    end
    require("lint").try_lint()
  end,
})
