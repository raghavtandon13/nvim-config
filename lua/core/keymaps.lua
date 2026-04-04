local pack = require("core.pack")
local util = require("core.util")

local map = function(mode, lhs, rhs, desc, opts)
  opts = opts or {}
  opts.desc = desc
  opts.silent = opts.silent ~= false
  vim.keymap.set(mode, lhs, rhs, opts)
end

local load = function(name, callback)
  return function(...)
    pack.load(name)
    return callback(...)
  end
end

map("n", "<C-\\>", load("smart-splits.nvim", function() require("smart-splits").move_cursor_previous() end), "Move to previous window")
map("n", "<C-h>", load("smart-splits.nvim", function() require("smart-splits").move_cursor_left() end), "Move cursor left")
map("n", "<C-j>", load("smart-splits.nvim", function() require("smart-splits").move_cursor_down() end), "Move cursor down")
map("n", "<C-k>", load("smart-splits.nvim", function() require("smart-splits").move_cursor_up() end), "Move cursor up")
map("n", "<C-l>", load("smart-splits.nvim", function() require("smart-splits").move_cursor_right() end), "Move cursor right")
map("n", "<C-w>down", "<C-w>j", "Focus window down")
map("n", "<C-w>left", "<C-w>h", "Focus window left")
map("n", "<C-w>right", "<C-w>l", "Focus window right")
map("n", "<C-w>up", "<C-w>k", "Focus window up")

map("n", "<M-,>", load("smart-splits.nvim", function() require("smart-splits").resize_left() end), "Resize split left")
map("n", "<M-.>", load("smart-splits.nvim", function() require("smart-splits").resize_right() end), "Resize split right")
map("n", "<M-/>", load("smart-splits.nvim", function() require("smart-splits").resize_down() end), "Resize split down")
map("n", "<M-;>", load("smart-splits.nvim", function() require("smart-splits").resize_up() end), "Resize split up")

map("n", "<C-Left>", "<cmd>bprevious<CR>", "Previous buffer")
map("n", "<C-Right>", "<cmd>bnext<CR>", "Next buffer")
map("n", "<leader>bb", "<cmd>bdelete<CR>", "Close buffer")
map("n", "<leader>ba", function()
  local current = vim.api.nvim_get_current_buf()
  for _, buffer in ipairs(vim.api.nvim_list_bufs()) do
    if buffer ~= current and vim.api.nvim_buf_is_loaded(buffer) then
      pcall(vim.api.nvim_buf_delete, buffer, {})
    end
  end
end, "Close other buffers")
map("n", "<leader>bh", load("smart-splits.nvim", function() require("smart-splits").swap_buf_left() end), "Swap buffer left")
map("n", "<leader>bj", load("smart-splits.nvim", function() require("smart-splits").swap_buf_down() end), "Swap buffer down")
map("n", "<leader>bk", load("smart-splits.nvim", function() require("smart-splits").swap_buf_up() end), "Swap buffer up")
map("n", "<leader>bl", load("smart-splits.nvim", function() require("smart-splits").swap_buf_right() end), "Swap buffer right")

map("n", "<C-s>", "<cmd>write<CR>", "Save")
map("n", "<leader>e", load("oil.nvim", function() require("oil").open_float(".") end), "File explorer")

map("n", "<leader>ca", function()
  vim.lsp.buf.code_action({ context = { only = { "quickfix", "refactor", "source" } } })
end, "Code action")
map("n", "<leader>rn", function()
  pack.load("inc-rename.nvim")
  vim.cmd("IncRename " .. vim.fn.expand("<cword>"))
end, "Rename")
map("n", "gd", load("snacks.nvim", function() Snacks.picker.lsp_definitions() end), "Goto definition")
map("n", "gD", vim.lsp.buf.declaration, "Goto declaration")
map("n", "gI", load("snacks.nvim", function() Snacks.picker.lsp_implementations() end), "Goto implementation")
map("n", "gr", load("snacks.nvim", function() Snacks.picker.lsp_references() end), "Goto references")
map("n", "<leader>D", load("snacks.nvim", function() Snacks.picker.lsp_type_definitions() end), "Type definition")

map("n", "[d", function() vim.diagnostic.goto_prev({ float = false }) end, "Previous diagnostic")
map("n", "]d", function() vim.diagnostic.goto_next({ float = false }) end, "Next diagnostic")
map("n", "<leader>dy", function()
  local line = vim.api.nvim_win_get_cursor(0)[1] - 1
  local diagnostics = vim.diagnostic.get(0, { lnum = line })
  if #diagnostics == 0 then
    vim.notify("No diagnostics on this line", vim.log.levels.WARN)
    return
  end
  vim.fn.setreg("+", diagnostics[1].message)
  vim.notify("Copied diagnostic message")
end, "Copy line diagnostic")

map("n", "<leader>cf", function()
  pack.load("conform.nvim")
  require("conform").format({ async = false, lsp_fallback = true, timeout_ms = 2000 })
end, "Format buffer")
map("n", "<leader>cl", function()
  pack.load("nvim-lint")
  require("lint").try_lint()
end, "Lint buffer")

map("n", "<C-a>", "gg<S-v>G", "Select all")
map("n", "<leader>cm", function() vim.api.nvim_put({ "" }, "c", true, true) end, "Insert check mark")
map("n", "<leader>tc", function() vim.opt.conceallevel = vim.opt.conceallevel:get() == 0 and 2 or 0 end, "Toggle conceal")
map("n", "<leader>tl", function() vim.wo.number = not vim.wo.number end, "Toggle line numbers")
map("n", "<leader>te", function()
  local enabled = vim.diagnostic.is_enabled()
  vim.diagnostic.enable(not enabled)
  vim.notify("Diagnostics " .. (enabled and "disabled" or "enabled"))
end, "Toggle diagnostics")
map("n", "c", '"_c', "Change without yank", { noremap = true })
map("n", "d", '"_d', "Delete without yank", { noremap = true })
map("n", "j", "v:count == 0 ? 'gj' : 'j'", "Down visual line", { expr = true })
map("n", "k", "v:count == 0 ? 'gk' : 'k'", "Up visual line", { expr = true })
map({ "n", "x", "o" }, "x", load("flash.nvim", function() require("flash").jump() end), "Flash")

map("n", "<leader>gl", load("snacks.nvim", function() Snacks.lazygit() end), "Open lazygit")
map("n", "<leader>gg", function()
  pack.load("neogit")
  vim.cmd.Neogit()
end, "Open neogit")

map("n", "zM", load("nvim-ufo", function() require("ufo").closeAllFolds() end), "Close all folds")
map("n", "zR", load("nvim-ufo", function() require("ufo").openAllFolds() end), "Open all folds")
map("n", "<leader>m", function()
  pack.load("treesj")
  vim.cmd.TSJToggle()
end, "Toggle split/join")

map("n", "<leader>,", load("snacks.nvim", function() Snacks.picker.buffers() end), "Search open buffers")
map("n", "<leader>?", load("snacks.nvim", function() Snacks.picker.recent() end), "Search recent files")
map("n", "<leader><space>", load("snacks.nvim", function() Snacks.picker.files({ cwd = util.root() }) end), "Search project files")
map("n", "<leader>s/", load("snacks.nvim", function() Snacks.picker.grep_buffers() end), "Grep open files")
map("n", "<leader>sa", load("snacks.nvim", function()
  Snacks.picker.files({
    cwd = "D:/",
    exclude = {
      "$RECYCLE.BIN",
      ".bun",
      ".cache",
      ".git",
      "node_modules",
      "nvim-data",
      "scoop",
      "target",
      "Temp",
      "uv",
      "venv",
      "wezterm",
      "Windows",
    },
    follow = true,
    hidden = true,
    ignored = true,
  })
end), "Search D drive")
map("n", "<leader>sd", load("snacks.nvim", function() Snacks.picker.diagnostics() end), "Search diagnostics")
map("n", "<leader>sg", load("snacks.nvim", function() Snacks.picker.grep({ cwd = util.root() }) end), "Grep project")
map("n", "<leader>sh", load("snacks.nvim", function() Snacks.picker.help() end), "Search help")
map("n", "<leader>sn", load("snacks.nvim", function() Snacks.picker.files({ cwd = vim.fn.stdpath("config") }) end), "Search Neovim config")
map("n", "<leader>so", load("snacks.nvim", function() Snacks.picker.files({ cwd = "D:/Notes" }) end), "Search notes")
map("n", "<leader>ss", load("snacks.nvim", function() Snacks.picker.pickers() end), "Search pickers")
map("n", "<leader>sw", load("snacks.nvim", function() Snacks.picker.grep_word() end), "Grep word")

vim.api.nvim_create_user_command("New", "vnew", {})
vim.cmd("cnoreabbrev new New")
vim.api.nvim_create_user_command("Hnew", "new", {})
vim.cmd("cnoreabbrev hnew Hnew")

vim.api.nvim_create_user_command("Run", function(opts)
  vim.cmd.vsplit()
  vim.cmd.term(table.concat(opts.fargs, " "))
end, { nargs = "+" })

vim.api.nvim_create_user_command("RunCode", function()
  local extension = vim.fn.expand("%:e")
  local root = util.root()
  local commands = {
    c = { default = "gcc % -o $fileBase && $fileBase" },
    cpp = { default = "g++ % -o $fileBase && $fileBase", competitive = "g++ -std=c++17 -Wall -O2 % -o $fileBase && $fileBase" },
    go = { default = "go run %" },
    js = { default = "node %" },
    lua = { default = "lua %" },
    py = { default = "python %" },
    rs = { default = "rustc % && $fileBase" },
    ts = { default = "tsc % && node $fileBase" },
  }

  local substitute = function(command)
    return command
      :gsub("%%", vim.fn.expand("%"))
      :gsub("$fileBase", vim.fn.expand("%:r"))
      :gsub("$filePath", vim.fn.expand("%:p"))
      :gsub("$file", vim.fn.expand("%"))
      :gsub("$dir", vim.fn.expand("%:p:h"))
      :gsub("$gitRoot", root)
  end

  local candidates = commands[extension]
  if not candidates then
    vim.notify("No runner configured for ." .. extension, vim.log.levels.WARN)
    return
  end

  local names = vim.tbl_keys(candidates)
  local run = function(choice)
    local command = candidates[choice]
    if not command then
      return
    end
    vim.cmd("botright 10new")
    vim.cmd.term("cd " .. root .. " && " .. substitute(command))
  end

  if #names == 1 then
    run(names[1])
    return
  end

  vim.ui.select(names, { prompt = "Choose a command:" }, run)
end, { desc = "Run the current file" })
