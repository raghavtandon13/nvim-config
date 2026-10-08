return {
    'nvim-treesitter/nvim-treesitter',
    build = ':TSUpdate',
    dependencies = {
        'nvim-treesitter/nvim-treesitter-textobjects',
    },
    event = {
        'BufRead',
        'BufNewFile',
    },
    config = function()
        require('nvim-treesitter').setup()

        local ensure_installed = {
            'bash',
            'c',
            'cpp',
            'css',
            'diff',
            'dockerfile',
            'fish',
            'gitcommit',
            'glsl',
            'go',
            'gomod',
            'hcl',
            'html',
            'javascript',
            'jsdoc',
            'json',
            'jsonc',
            'lua',
            'luadoc',
            'markdown',
            'markdown_inline',
            'prisma',
            'python',
            'query',
            'regex',
            'rust',
            'scss',
            'sql',
            'terraform',
            'toml',
            'tsx',
            'typescript',
            'vim',
            'vimdoc',
            'xml',
            'yaml',
        }
        local installed = require('nvim-treesitter').get_installed()
        local missing = vim.tbl_filter(
            function(lang) return not vim.tbl_contains(installed, lang) end,
            ensure_installed
        )

        if #missing > 0 then require('nvim-treesitter').install(missing) end

        local function start_treesitter(buf)
            local ok, stats = pcall(vim.uv.fs_stat, vim.api.nvim_buf_get_name(buf))

            if ok and stats and stats.size > 102400 then return end

            pcall(vim.treesitter.start, buf)
            pcall(function() vim.treesitter.get_parser(buf):parse(true) end)

            vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
        end

        local function try_start(buf)
            local ft = vim.bo[buf].filetype

            if ft == '' then return end

            local lang = vim.treesitter.language.get_lang(ft) or ft
            local ok, has_parser = pcall(vim.treesitter.language.add, lang)

            if not ok or not has_parser then return end

            start_treesitter(buf)
        end

        vim.api.nvim_create_autocmd('FileType', {
            callback = function(args) try_start(args.buf) end,
        })
        try_start(0)
    end,
}
