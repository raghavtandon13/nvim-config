return {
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
            local wezterm_path = 'C:/Users/ragha/scoop/apps/wezterm/current/wezterm-gui.exe'

            dap.defaults.fallback.external_terminal = {
                command = wezterm_path,
                args = {
                    'start',
                },
            }

            local ui = require('dapui')

            require('nvim-dap-virtual-text').setup({})
            require('dapui').setup({
                force_buffers = true,
                expand_lines = true,
                controls = {
                    element = 'scopes',
                    enabled = true,
                    icons = {
                        step_over = '',
                        terminate = '',
                        step_out = '',
                        step_into = '',
                        step_back = '',
                        run_last = '',
                        play = '',
                        pause = '',
                        disconnect = '',
                    },
                    element_mappings = {},
                },
                floating = {
                    border = 'single',
                    mappings = {
                        close = {
                            'q',
                            '<Esc>',
                        },
                    },
                },
                icons = {
                    collapsed = '',
                    expanded = '',
                    current_frame = '',
                },
                layouts = {
                    {
                        position = 'left',
                        size = 40,
                        elements = {
                            {
                                size = 0.25,
                                id = 'scopes',
                            },
                        },
                    },
                },
                mappings = {
                    edit = 'e',
                    toggle = 't',
                    repl = 'r',
                    remove = 'd',
                    open = 'o',
                    expand = {
                        '<CR>',
                        '<2-LeftMouse>',
                    },
                },
                render = {
                    indent = 1,
                    max_value_lines = 100,
                },
            })

            --[[ Setting up Adapters and Configurations ]]
            -- Python Adapter and Configuration
            local path = '~/AppData/Local/nvim-data/mason/packages/debugpy/venv/Scripts/python.exe'

            require('dap-python').setup(path)

            dap.configurations.python = {
                {
                    request = 'launch',
                    type = 'python',
                    name = 'Launch file',
                    program = '${file}',
                },
            }
            -- JavaScript Adapter and Configuration
            require('dap').adapters['pwa-node'] = {
                port = '${port}',
                type = 'server',
                host = 'localhost',
                -- Adapter at Downloads/webdev
                executable = {
                    command = 'node',
                    args = {
                        'C:/Users/ragha/Downloads/webdev/js-debug/src/dapDebugServer.js',
                        '${port}',
                    },
                },
            }
            require('dap').configurations.javascript = {
                {
                    cwd = '${workspaceFolder}',
                    type = 'pwa-node',
                    name = 'Launch file',
                    program = '${file}',
                    request = 'launch',
                },
            }

            vim.fn.sign_define('DapBreakpoint', {
                texthl = 'red',
                text = '',
                numhl = '',
                linehl = '',
            })
            vim.keymap.set('n', '<space>gb', dap.run_to_cursor)
            vim.keymap.set('n', '<space>b', dap.toggle_breakpoint)
            vim.keymap.set(
                'n',
                '<space>?',
                function()
                    require('dapui').eval(nil, {
                        enter = true,
                    })
                end
            )
            vim.keymap.set('n', '<F1>', dap.continue)
            vim.keymap.set('n', '<F2>', dap.step_into)
            vim.keymap.set('n', '<F3>', dap.step_over)
            vim.keymap.set('n', '<F4>', dap.step_out)
            vim.keymap.set('n', '<F5>', dap.step_back)
            vim.keymap.set('n', '<F13>', dap.restart)

            function dap.listeners.before.attach.dapui_config() ui.open() end

            function dap.listeners.before.launch.dapui_config() ui.open() end

            function dap.listeners.before.event_terminated.dapui_config() ui.close() end

            function dap.listeners.before.event_exited.dapui_config() ui.close() end
        end,
    },
}
