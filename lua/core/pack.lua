local definitions = require("plugins")

local M = {}
local registry = {}

local function normalize_event(event)
  if event == "VeryLazy" then
    return "User", "VeryLazy"
  end
  return event, nil
end

local function setup_packpath()
  local site = vim.fs.joinpath(vim.fn.stdpath("data"), "site")
  if not vim.tbl_contains(vim.opt.packpath:get(), site) then
    vim.opt.packpath:append(site)
  end
end

local function add(plugin)
  vim.pack.add({ plugin.spec }, { confirm = false, load = true })
end

local function configure(plugin)
  if plugin.configured or not plugin.config then
    plugin.configured = true
    return
  end

  plugin.config()
  plugin.configured = true
end

function M.load(name)
  local plugin = registry[name]
  if not plugin or plugin.loaded then
    return
  end

  for _, dep in ipairs(plugin.deps or {}) do
    M.load(dep)
  end

  add(plugin)
  configure(plugin)
  plugin.loaded = true
end

local function create_event_loader(plugin, event, pattern)
  local actual_event, user_pattern = normalize_event(event)
  vim.api.nvim_create_autocmd(actual_event, {
    group = vim.api.nvim_create_augroup("pack_" .. plugin.name .. "_" .. actual_event, { clear = true }),
    pattern = pattern or user_pattern,
    once = true,
    callback = function(args)
      M.load(plugin.name)
      if plugin.name == "crates.nvim" and vim.endswith(vim.api.nvim_buf_get_name(args.buf), "Cargo.toml") then
        vim.keymap.set("n", "<leader>cr", "<cmd>Crates show_popup<CR>", {
          buffer = args.buf,
          desc = "Rust crates popup",
          silent = true,
        })
      end
    end,
  })
end

local function create_command_loader(plugin, command)
  vim.api.nvim_create_user_command(command, function(opts)
    pcall(vim.api.nvim_del_user_command, command)
    M.load(plugin.name)
    vim.cmd({
      cmd = command,
      args = opts.fargs,
      bang = opts.bang,
      mods = opts.smods,
      range = opts.range,
    })
  end, {
    bang = true,
    nargs = "*",
    range = true,
  })
end

function M.has(name)
  return registry[name] and registry[name].loaded or false
end

function M.setup()
  setup_packpath()

  for _, plugin in ipairs(definitions) do
    registry[plugin.name] = plugin
  end

  vim.api.nvim_create_autocmd("VimEnter", {
    group = vim.api.nvim_create_augroup("core_verylazy", { clear = true }),
    once = true,
    callback = function()
      vim.api.nvim_exec_autocmds("User", { pattern = "VeryLazy", modeline = false })
    end,
  })

  for _, plugin in ipairs(definitions) do
    if plugin.startup then
      M.load(plugin.name)
    end

    if plugin.event then
      local events = type(plugin.event) == "table" and plugin.event or { plugin.event }
      for _, event in ipairs(events) do
        create_event_loader(plugin, event)
      end
    end

    if plugin.ft then
      for _, filetype in ipairs(plugin.ft) do
        create_event_loader(plugin, "FileType", filetype)
      end
    end

    if plugin.cmd then
      for _, command in ipairs(plugin.cmd) do
        create_command_loader(plugin, command)
      end
    end
  end

  vim.api.nvim_create_user_command("PackUpdate", function()
    vim.pack.update()
  end, { desc = "Update plugins managed by vim.pack()" })
end

return M
