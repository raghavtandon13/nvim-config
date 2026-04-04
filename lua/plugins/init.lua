local groups = {
  require("plugins.ui"),
  require("plugins.editing"),
  require("plugins.lsp"),
  require("plugins.git"),
}

local plugins = {}

for _, group in ipairs(groups) do
  vim.list_extend(plugins, group)
end

for _, plugin in ipairs(plugins) do
  plugin.spec = { name = plugin.name, src = plugin.src }
end

return plugins
