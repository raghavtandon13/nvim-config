local gh = function(repo)
  return "https://github.com/" .. repo
end

return {
  {
    name = "smart-splits.nvim",
    src = gh("mrjones2014/smart-splits.nvim"),
    config = function()
      require("smart-splits").setup({})
    end,
  },
  {
    name = "oil.nvim",
    src = gh("stevearc/oil.nvim"),
    deps = { "nvim-web-devicons" },
    cmd = { "Oil" },
    config = function()
      require("oil").setup({
        keymaps = { ["q"] = { "actions.close", mode = "n" } },
        float = { border = "rounded", max_height = 0.80, max_width = 0.40, padding = 2 },
      })
    end,
  },
  {
    name = "flash.nvim",
    src = gh("folke/flash.nvim"),
    config = function()
      require("flash").setup({})
    end,
  },
  {
    name = "mini.pairs",
    src = gh("echasnovski/mini.pairs"),
    event = "InsertEnter",
    config = function()
      require("mini.pairs").setup()
    end,
  },
  {
    name = "mini.surround",
    src = gh("echasnovski/mini.surround"),
    event = "VeryLazy",
    config = function()
      require("mini.surround").setup()
    end,
  },
  {
    name = "mini.move",
    src = gh("echasnovski/mini.move"),
    event = "VeryLazy",
    config = function()
      require("mini.move").setup({
        mappings = {
          down = "<C-M-down>",
          left = "<C-M-left>",
          line_down = "<C-M-down>",
          line_left = "<C-M-left>",
          line_right = "<C-M-right>",
          line_up = "<C-M-up>",
          right = "<C-M-right>",
          up = "<C-M-up>",
        },
      })
    end,
  },
  {
    name = "nvim-colorizer.lua",
    src = gh("catgoose/nvim-colorizer.lua"),
    event = "BufReadPre",
    config = function()
      require("colorizer").setup({
        filetypes = { "*", cmp_docs = { always_update = true } },
        user_default_options = {
          mode = "virtualtext",
          names = true,
          tailwind = "both",
          tailwind_opts = { update_names = true },
          virtualtext_inline = "before",
        },
      })
    end,
  },
  {
    name = "rainbow_csv.nvim",
    src = gh("cameron-wags/rainbow_csv.nvim"),
    ft = { "csv", "tsv", "csv_semicolon", "csv_whitespace", "csv_pipe", "rfc_csv", "rfc_semicolon" },
    config = function()
      require("rainbow_csv").setup()
    end,
  },
  {
    name = "csvview.nvim",
    src = gh("hat0uma/csvview.nvim"),
    ft = { "csv", "tsv", "csv_semicolon", "csv_whitespace", "csv_pipe", "rfc_csv", "rfc_semicolon" },
    config = function()
      require("csvview").setup({ view = { display_mode = "border" } })
      vim.cmd.CsvViewEnable()
    end,
  },
  {
    name = "nvim-treesitter",
    src = gh("nvim-treesitter/nvim-treesitter"),
    deps = { "nvim-treesitter-textobjects" },
    event = { "BufReadPost", "BufNewFile" },
    config = function()
      require("nvim-treesitter.configs").setup({
        auto_install = false,
        ensure_installed = { "go", "javascript", "lua", "python", "rust", "typescript" },
        highlight = {
          enable = true,
          disable = function(_, buf)
            local name = vim.api.nvim_buf_get_name(buf)
            local ok, stats = pcall(vim.uv.fs_stat, name)
            return ok and stats and stats.size > 100 * 1024
          end,
        },
        incremental_selection = {
          enable = true,
          keymaps = {
            init_selection = "<C-Space>",
            node_decremental = "<M-Space>",
            node_incremental = "<C-Space>",
            scope_incremental = "<C-s>",
          },
        },
        indent = { enable = true },
        textobjects = {
          move = {
            enable = true,
            goto_next_end = { ["]["] = "@class.outer", ["]M"] = "@function.outer" },
            goto_next_start = { ["]]"] = "@class.outer", ["]m"] = "@function.outer" },
            goto_previous_end = { ["[]"] = "@class.outer", ["[M"] = "@function.outer" },
            goto_previous_start = { ["[["] = "@class.outer", ["[m"] = "@function.outer" },
            set_jumps = true,
          },
          select = {
            enable = true,
            keymaps = {
              ["aa"] = "@parameter.outer",
              ["ac"] = "@class.outer",
              ["af"] = "@function.outer",
              ["ia"] = "@parameter.inner",
              ["ic"] = "@class.inner",
              ["if"] = "@function.inner",
            },
            lookahead = true,
          },
          swap = {
            enable = true,
            swap_next = { ["<leader>a"] = "@parameter.inner" },
            swap_previous = { ["<leader>A"] = "@parameter.inner" },
          },
        },
      })
    end,
  },
  {
    name = "nvim-treesitter-textobjects",
    src = gh("nvim-treesitter/nvim-treesitter-textobjects"),
  },
  {
    name = "promise-async",
    src = gh("kevinhwang91/promise-async"),
  },
  {
    name = "nvim-ufo",
    src = gh("kevinhwang91/nvim-ufo"),
    deps = { "promise-async" },
    event = "BufReadPost",
    config = function()
      local handler = function(virt_text, lnum, end_lnum, width, truncate)
        local new_virt_text = {}
        local suffix = (" 󰁂 %d "):format(end_lnum - lnum)
        local suffix_width = vim.fn.strdisplaywidth(suffix)
        local target_width = width - suffix_width
        local current_width = 0

        for _, chunk in ipairs(virt_text) do
          local text = chunk[1]
          local chunk_width = vim.fn.strdisplaywidth(text)
          if target_width > current_width + chunk_width then
            table.insert(new_virt_text, chunk)
          else
            text = truncate(text, target_width - current_width)
            table.insert(new_virt_text, { text, chunk[2] })
            chunk_width = vim.fn.strdisplaywidth(text)
            if current_width + chunk_width < target_width then
              suffix = suffix .. (" "):rep(target_width - current_width - chunk_width)
            end
            break
          end
          current_width = current_width + chunk_width
        end

        table.insert(new_virt_text, { suffix, "MoreMsg" })
        return new_virt_text
      end

      require("ufo").setup({ fold_virt_text_handler = handler })
    end,
  },
  {
    name = "todo-comments.nvim",
    src = gh("folke/todo-comments.nvim"),
    deps = { "plenary.nvim" },
    event = "BufReadPost",
    config = function()
      require("todo-comments").setup({
        keywords = { NOTE = { alt = { "todo" }, color = "hint", icon = " " } },
        signs = true,
      })
    end,
  },
  {
    name = "inc-rename.nvim",
    src = gh("smjonas/inc-rename.nvim"),
    cmd = { "IncRename" },
    config = function()
      require("inc_rename").setup({})
    end,
  },
  {
    name = "treesj",
    src = gh("Wansmer/treesj"),
    deps = { "nvim-treesitter" },
    cmd = { "TSJJoin", "TSJSplit", "TSJToggle" },
    config = function()
      require("treesj").setup({ max_join_length = 20201120 })
    end,
  },
  {
    name = "vim-visual-multi",
    src = gh("mg979/vim-visual-multi"),
    event = "VeryLazy",
  },
}
