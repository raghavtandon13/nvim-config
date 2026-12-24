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
    -- Statusline parts with no background fall back to StatusLine's, so clear it
    -- on every theme to keep the lualine middle transparent (gruvbox fills it).
    for _, group in ipairs({ 'StatusLine', 'StatusLineNC' }) do
        local hl = vim.api.nvim_get_hl(0, { name = group, link = false })
        hl.bg = nil
        vim.api.nvim_set_hl(0, group, hl)
    end
    -- Tuned for dark themes; white line numbers vanish on a light one.
    if vim.o.background == 'light' then return end
    for group, hl in pairs(overrides) do
        vim.api.nvim_set_hl(0, group, hl)
    end
end

vim.api.nvim_create_autocmd('ColorScheme', {
    group = vim.api.nvim_create_augroup('config_highlights', { clear = true }),
    callback = apply,
})
apply()
