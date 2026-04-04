local gh = function(repo)
  return "https://github.com/" .. repo
end

return {
  {
    name = "rose-pine",
    src = gh("rose-pine/neovim"),
    startup = true,
    config = function()
      require("rose-pine").setup({
        styles = { transparency = true, italic = false },
        highlight_groups = { Comment = { italic = true, blend = 100 } },
      })
      vim.cmd.colorscheme("rose-pine-main")
    end,
  },
  {
    name = "nvim-web-devicons",
    src = gh("nvim-tree/nvim-web-devicons"),
    event = "UIEnter",
    config = function()
      require("nvim-web-devicons").setup({})
    end,
  },
  {
    name = "nui.nvim",
    src = gh("MunifTanjim/nui.nvim"),
  },
  {
    name = "plenary.nvim",
    src = gh("nvim-lua/plenary.nvim"),
  },
  {
    name = "snacks.nvim",
    src = gh("folke/snacks.nvim"),
    deps = { "nvim-web-devicons" },
    event = "UIEnter",
    config = function()
      require("snacks").setup({
        bigfile = { enabled = true },
        dashboard = {
          preset = {
            keys = {
              { icon = " ", key = "f", desc = "Find File", action = function() Snacks.picker.files() end },
              { icon = " ", key = "g", desc = "Find Text", action = function() Snacks.picker.grep() end },
              { icon = " ", key = "r", desc = "Recent Files", action = function() Snacks.picker.recent() end },
              {
                icon = " ",
                key = "c",
                desc = "Config",
                action = function()
                  Snacks.picker.files({ cwd = vim.fn.stdpath("config") })
                end,
              },
              { icon = " ", key = "q", desc = "Quit", action = ":qa" },
            },
          },
          sections = {
            { pane = 1, { section = "header", padding = 1 }, { section = "keys", gap = 1 } },
          },
        },
        indent = { enabled = true, scope = { enabled = false } },
        input = { enabled = true },
        lazygit = { enabled = true },
        notifier = { enabled = false },
        picker = {
          layout = "custom",
          layouts = {
            custom = {
              preview = "main",
              layout = {
                box = "vertical",
                backdrop = false,
                border = "none",
                height = 0.40,
                position = "bottom",
                title = " {title} {live} {flags}",
                title_pos = "left",
                width = 0,
                { win = "input", height = 1, border = "bottom" },
                {
                  box = "horizontal",
                  { win = "list", border = "none" },
                  { win = "preview", border = "left", title = "{preview}", width = 0.60 },
                },
              },
            },
          },
          win = {
            input = {
              keys = {
                ["<C-d>"] = { "bufdelete", mode = { "i", "n" } },
                ["<C-x>"] = { "edit_vsplit", mode = { "i", "n" } },
              },
            },
          },
        },
        quickfile = { enabled = true },
      })
    end,
  },
  {
    name = "which-key.nvim",
    src = gh("folke/which-key.nvim"),
    event = "VeryLazy",
    config = function()
      local wk = require("which-key")
      wk.setup({
        expand = 1,
        icons = { mappings = false },
        preset = "helix",
        win = { border = "single" },
      })
      wk.add({
        { "<leader>b", group = "[B]uffer" },
        { "<leader>c", group = "[C]ode" },
        { "<leader>d", group = "[D]iagnostics" },
        { "<leader>g", group = "[G]it" },
        { "<leader>r", group = "[R]ename" },
        { "<leader>s", group = "[S]earch" },
        { "<leader>t", group = "[T]oggle" },
      })
    end,
  },
  {
    name = "noice.nvim",
    src = gh("folke/noice.nvim"),
    deps = { "nui.nvim" },
    event = "VeryLazy",
    config = function()
      require("noice").setup({
        cmdline = { enabled = true, view = "cmdline" },
        lsp = {
          progress = { enabled = false },
          override = {
            ["cmp.entry.get_documentation"] = true,
            ["vim.lsp.util.convert_input_to_markdown_lines"] = true,
            ["vim.lsp.util.stylize_markdown"] = true,
          },
        },
        presets = { inc_rename = true, long_message_to_split = true, lsp_doc_border = true },
        routes = {
          { filter = { event = "notify", find = "No information available" }, opts = { skip = true } },
          { filter = { event = "notify", find = "There were issues reported" }, opts = { skip = true } },
          {
            filter = { event = "msg_show", any = { { find = "fewer lines" }, { find = "is deprecated" } } },
            opts = { skip = true },
          },
        },
      })
    end,
  },
  {
    name = "lualine.nvim",
    src = gh("nvim-lualine/lualine.nvim"),
    deps = { "nvim-web-devicons", "lsp-progress.nvim", "nvim-lightbulb", "noice.nvim" },
    event = "UIEnter",
    config = function()
      local util = require("core.util")
      local colors = {
        accent = "#799dd9",
        black = "#080808",
        green = "#a9b665",
        red = "#ff5189",
        slate = "#161819",
        violet = "#313244",
        white = "#c6c6c6",
      }

      require("lualine").setup({
        options = {
          component_separators = "|",
          disabled_filetypes = { "snacks_dashboard" },
          icons_enabled = true,
          section_separators = { left = "", right = "" },
          theme = {
            inactive = {
              a = { bg = colors.black, fg = colors.white },
              b = { bg = colors.black, fg = colors.white },
              c = { fg = colors.white },
            },
            insert = { a = { bg = colors.green, fg = colors.black } },
            normal = {
              a = { bg = colors.violet, fg = colors.accent },
              b = { bg = colors.black, fg = colors.white },
              c = { bg = colors.slate, fg = colors.white },
              y = { bg = colors.black, fg = colors.white },
            },
            replace = { a = { bg = colors.red, fg = colors.black } },
            visual = { a = { bg = "#ea6962", fg = colors.black } },
          },
        },
        sections = {
          lualine_a = { "mode" },
          lualine_b = {
            "branch",
            {
              function()
                return util.root_name()
              end,
              color = { fg = "#ff9e64", gui = "italic" },
            },
            "selectioncount",
            {
              "diagnostics",
              symbols = { error = " ", hint = " ", info = " ", warn = " " },
            },
            {
              "diff",
              source = function()
                local gitsigns = vim.b.gitsigns_status_dict
                if not gitsigns then
                  return nil
                end
                return {
                  added = gitsigns.added,
                  modified = gitsigns.changed,
                  removed = gitsigns.removed,
                }
              end,
              symbols = { added = " ", modified = " ", removed = " " },
            },
            {
              function()
                local ok, bulb = pcall(require, "nvim-lightbulb")
                return ok and bulb.get_status_text() or ""
              end,
              color = { fg = "#ff9e64" },
            },
            {
              function()
                local ok, api = pcall(function()
                  return require("noice").api.status.mode
                end)
                if not ok or not api.has() then
                  return ""
                end
                return api.get():match("recording @[A-Za-z]") or ""
              end,
              color = { fg = "#ff9e64" },
            },
          },
          lualine_x = { { "searchcount", color = { fg = "#ff9e64" } } },
          lualine_y = {
            function()
              local ok, progress = pcall(require, "lsp-progress")
              return ok and progress.progress({}) or ""
            end,
          },
          lualine_z = {
            {
              "buffers",
              symbols = { alternate_file = "", directory = "", modified = " ●" },
            },
          },
        },
      })
    end,
  },
}
