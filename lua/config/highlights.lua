-- Overrides on top of the colorscheme. Applied now (the theme loads first,
-- see plugins/ui.lua) and again on every :colorscheme switch.
local overrides = {
    CursorLineNr = { fg = '#ffffff' },
    DiagnosticVirtualTextError = { fg = '#ea6962' },
    DiagnosticVirtualTextHint = { fg = '#a9b665' },
    DiagnosticVirtualTextWarn = { fg = '#d8a657' },
    FloatBorder = { bg = 'NONE' },
    NormalFloat = { bg = 'NONE' },
    Pmenu = { bg = 'NONE' },
}

local function apply()
    for group, hl in pairs(overrides) do
        vim.api.nvim_set_hl(0, group, hl)
    end
end

vim.api.nvim_create_autocmd('ColorScheme', {
    group = vim.api.nvim_create_augroup('config_highlights', { clear = true }),
    callback = apply,
})
apply()
