-- Headless updater for Mason-installed LSPs/formatters/linters, run by topgrade.
-- mason.nvim is lazy-loaded (event = VeryLazy), so it must be force-loaded
-- before use; :MasonUpdate only refreshes the registry index, not installed
-- packages, so each installed package is reinstalled to pull its latest version.
require('lazy').load({ plugins = { 'mason.nvim' } })
local registry = require('mason-registry')

local function finish()
    vim.schedule(function()
        print('Mason update finished')
        vim.cmd('qa')
    end)
end

registry.refresh(function()
    local installed = registry.get_installed_packages()
    local pending = #installed
    if pending == 0 then
        finish()
        return
    end
    for _, pkg in ipairs(installed) do
        pkg:install():once('closed', function()
            pending = pending - 1
            if pending <= 0 then finish() end
        end)
    end
end)
