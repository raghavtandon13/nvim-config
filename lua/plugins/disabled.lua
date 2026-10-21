-- Parked plugins: kept here so they are easy to turn back on, never installed
-- while `enabled = false`. Delete an entry once you know you won't want it.
return {
    { 'folke/trouble.nvim', enabled = false, opts = { focus = true, pinned = true } },
    { 'mbbill/undotree', enabled = false },
    { 'ThePrimeagen/git-worktree.nvim', enabled = false, event = 'VeryLazy', opts = {} },
    -- Replaced by vim.lsp.inlay_hint (<leader>th)
    { 'MysticalDevil/inlay-hints.nvim', enabled = false, event = 'LspAttach', opts = { autocmd = { enable = false } } },
    -- Replaced by snacks.indent
    {
        'lukas-reineke/indent-blankline.nvim',
        main = 'ibl',
        enabled = false,
        event = 'BufReadPre',
        opts = {
            scope = { enabled = false },
            exclude = { filetypes = { 'text', 'markdown', 'yaml' } },
            indent = { char = '│' },
        },
    },
    {
        'echasnovski/mini.indentscope',
        version = '*',
        enabled = false,
        config = function()
            require('mini.indentscope').setup({
                symbol = '|',
                draw = { animation = require('mini.indentscope').gen_animation.none() },
            })
        end,
    },
    {
        'arsham/listish.nvim',
        enabled = false,
        dependencies = { 'arsham/arshlib.nvim', 'nvim-treesitter/nvim-treesitter-textobjects' },
        opts = { signs = { qflist = '' }, extmarks = { qflist_text = 'Quickfix' } },
        keys = { '<leader>qq' },
        ft = { 'qf' },
    },

    -- Debugger. The paths are from the Windows machine.
    {
        'mfussenegger/nvim-dap',
        enabled = false,
        dependencies = {
            'rcarriga/nvim-dap-ui',
            'nvim-neotest/nvim-nio',
            'theHamsta/nvim-dap-virtual-text',
            'mfussenegger/nvim-dap-python',
        },
        config = function()
            local dap = require('dap')
            local ui = require('dapui')

            dap.defaults.fallback.external_terminal = {
                command = 'C:/Users/ragha/scoop/apps/wezterm/current/wezterm-gui.exe',
                args = { 'start' },
            }

            require('nvim-dap-virtual-text').setup({})
            ui.setup({
                force_buffers = true,
                expand_lines = true,
                controls = {
                    element = 'scopes',
                    enabled = true,
                    icons = {
                        play = '',
                        pause = '',
                        step_into = '',
                        step_over = '',
                        step_out = '',
                        step_back = '',
                        run_last = '',
                        terminate = '',
                        disconnect = '',
                    },
                    element_mappings = {},
                },
                floating = { border = 'single', mappings = { close = { 'q', '<Esc>' } } },
                icons = { collapsed = '', expanded = '', current_frame = '' },
                layouts = { { position = 'left', size = 40, elements = { { id = 'scopes', size = 0.25 } } } },
                mappings = {
                    edit = 'e',
                    toggle = 't',
                    repl = 'r',
                    remove = 'd',
                    open = 'o',
                    expand = { '<CR>', '<2-LeftMouse>' },
                },
                render = { indent = 1, max_value_lines = 100 },
            })

            -- Python
            require('dap-python').setup('~/AppData/Local/nvim-data/mason/packages/debugpy/venv/Scripts/python.exe')
            dap.configurations.python = {
                { type = 'python', request = 'launch', name = 'Launch file', program = '${file}' },
            }

            -- JavaScript (js-debug adapter in Downloads/webdev)
            dap.adapters['pwa-node'] = {
                type = 'server',
                host = 'localhost',
                port = '${port}',
                executable = {
                    command = 'node',
                    args = { 'C:/Users/ragha/Downloads/webdev/js-debug/src/dapDebugServer.js', '${port}' },
                },
            }
            dap.configurations.javascript = {
                {
                    type = 'pwa-node',
                    request = 'launch',
                    name = 'Launch file',
                    program = '${file}',
                    cwd = '${workspaceFolder}',
                },
            }

            vim.fn.sign_define('DapBreakpoint', { text = '', texthl = 'red', linehl = '', numhl = '' })
            -- NOTE: <leader>gb and <leader>? clash with gitsigns blame and the
            -- recent-files picker; pick new keys before enabling this.
            vim.keymap.set('n', '<space>gb', dap.run_to_cursor)
            vim.keymap.set('n', '<space>b', dap.toggle_breakpoint)
            vim.keymap.set('n', '<space>?', function() ui.eval(nil, { enter = true }) end)
            vim.keymap.set('n', '<F1>', dap.continue)
            vim.keymap.set('n', '<F2>', dap.step_into)
            vim.keymap.set('n', '<F3>', dap.step_over)
            vim.keymap.set('n', '<F4>', dap.step_out)
            vim.keymap.set('n', '<F5>', dap.step_back)
            vim.keymap.set('n', '<F13>', dap.restart)

            dap.listeners.before.attach.dapui_config = ui.open
            dap.listeners.before.launch.dapui_config = ui.open
            dap.listeners.before.event_terminated.dapui_config = ui.close
            dap.listeners.before.event_exited.dapui_config = ui.close
        end,
    },
}
