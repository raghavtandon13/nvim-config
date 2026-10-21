-- nvim-treesitter (main branch): installs parsers; Neovim itself highlights.
-- stylua: ignore
local parsers = {
    'bash', 'c', 'cpp', 'css', 'diff', 'dockerfile', 'fish', 'gitcommit', 'glsl', 'go', 'gomod', 'hcl', 'html',
    'javascript', 'jsdoc', 'json', 'lua', 'luadoc', 'markdown', 'markdown_inline', 'prisma', 'python', 'query',
    'regex', 'rust', 'scss', 'sql', 'terraform', 'toml', 'tsx', 'typescript', 'vim', 'vimdoc', 'xml', 'yaml',
}

return {
    'nvim-treesitter/nvim-treesitter',
    build = ':TSUpdate',
    dependencies = { 'nvim-treesitter/nvim-treesitter-textobjects' },
    event = { 'BufRead', 'BufNewFile' },
    config = function()
        local ts = require('nvim-treesitter')
        ts.setup()

        local installed = ts.get_installed()
        local missing = vim.tbl_filter(function(lang) return not vim.tbl_contains(installed, lang) end, parsers)
        if #missing > 0 then ts.install(missing) end

        -- There is no jsonc parser any more; the json one handles comments
        vim.treesitter.language.register('json', 'jsonc')

        local function try_start(buf)
            local ft = vim.bo[buf].filetype
            if ft == '' then return end
            local ok, has_parser = pcall(vim.treesitter.language.add, vim.treesitter.language.get_lang(ft) or ft)
            if not ok or not has_parser then return end

            -- Skip files over 100 KB
            local stat = vim.uv.fs_stat(vim.api.nvim_buf_get_name(buf))
            if stat and stat.size > 102400 then return end

            pcall(vim.treesitter.start, buf)
            pcall(function() vim.treesitter.get_parser(buf):parse(true) end)
            vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
        end

        vim.api.nvim_create_autocmd('FileType', {
            group = vim.api.nvim_create_augroup('treesitter_start', { clear = true }),
            callback = function(args) try_start(args.buf) end,
        })
        try_start(0)
    end,
}
