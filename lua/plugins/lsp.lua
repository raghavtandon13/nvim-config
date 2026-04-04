local gh = function(repo)
  return "https://github.com/" .. repo
end

return {
  {
    name = "cmp-nvim-lsp",
    src = gh("hrsh7th/cmp-nvim-lsp"),
  },
  {
    name = "cmp-path",
    src = gh("hrsh7th/cmp-path"),
  },
  {
    name = "lazydev.nvim",
    src = gh("folke/lazydev.nvim"),
    ft = { "lua" },
    config = function()
      require("lazydev").setup({
        library = { { path = "${3rd}/luv/library", words = { "vim%.uv" } } },
      })
    end,
  },
  {
    name = "lspkind-nvim",
    src = gh("onsails/lspkind-nvim"),
    config = function()
      require("lspkind").init({ symbol_map = { Color = "󰝤", Supermaven = "" } })
    end,
  },
  {
    name = "nvim-cmp",
    src = gh("hrsh7th/nvim-cmp"),
    deps = { "cmp-nvim-lsp", "cmp-path", "lazydev.nvim", "lspkind-nvim" },
    event = "InsertEnter",
    config = function()
      local cmp = require("cmp")
      cmp.setup({
        completion = { completeopt = "menu,menuone,noinsert" },
        mapping = cmp.mapping.preset.insert({
          ["<C-b>"] = cmp.mapping.scroll_docs(-4),
          ["<C-f>"] = cmp.mapping.scroll_docs(4),
          ["<C-i>"] = cmp.mapping.complete(),
          ["<CR>"] = cmp.mapping.confirm({ behavior = cmp.ConfirmBehavior.Replace, select = true }),
        }),
        sources = {
          { name = "nvim_lsp" },
          { name = "path" },
        },
        window = {
          completion = { border = "rounded" },
          documentation = { border = "rounded" },
        },
      })
    end,
  },
  {
    name = "nvim-lspconfig",
    src = gh("neovim/nvim-lspconfig"),
    deps = { "cmp-nvim-lsp" },
    event = { "BufReadPre", "BufNewFile" },
    config = function()
      local capabilities = require("cmp_nvim_lsp").default_capabilities()
      local servers = {
        biome = {
          cmd = { "biome", "lsp-proxy" },
          filetypes = { "javascript", "javascriptreact", "json", "jsonc", "typescript", "typescriptreact" },
          root_dir = function(bufnr, on_dir)
            local root = vim.fs.root(vim.api.nvim_buf_get_name(bufnr), { "biome.json", "biome.jsonc" })
            on_dir(root)
          end,
          single_file_support = false,
        },
        clangd = {},
        gopls = {},
        lua_ls = {},
        postgres_lsp = {},
        pyright = {},
        rust_analyzer = {},
        tailwindcss = {},
        tsgo = {},
        ty = {},
      }

      for server, config in pairs(servers) do
        config.capabilities = capabilities
        vim.lsp.config(server, config)
        vim.lsp.enable(server)
      end
    end,
  },
  {
    name = "mason.nvim",
    src = gh("williamboman/mason.nvim"),
    cmd = { "Mason", "MasonInstall", "MasonUpdate" },
    config = function()
      require("mason").setup({ ui = { border = "single", height = 0.80 } })
    end,
  },
  {
    name = "conform.nvim",
    src = gh("stevearc/conform.nvim"),
    cmd = { "ConformInfo" },
    config = function()
      require("conform").setup({
        formatters_by_ft = {
          bashrc = { "shfmt" },
          c = { "clang-format" },
          cpp = { "clang-format" },
          css = { "prettierd" },
          go = { "gofmt" },
          html = { "biome" },
          javascript = { "biome" },
          javascriptreact = { "biome" },
          json = { "biome" },
          jsonc = { "biome" },
          lua = { "stylua" },
          markdown = { "prettierd" },
          prisma = { "prettierd" },
          python = { "ruff_format" },
          rust = { "rustfmt" },
          sh = { "shfmt" },
          sql = { "pg_format" },
          terraform = { "prettierd" },
          typescript = { "biome" },
          typescriptreact = { "biome" },
          yaml = { "prettierd" },
        },
        notify_on_error = false,
      })
    end,
  },
  {
    name = "nvim-lint",
    src = gh("mfussenegger/nvim-lint"),
    event = "BufWritePost",
    config = function()
      require("lint").linters_by_ft = {
        javascript = { "eslint_d" },
        javascriptreact = { "eslint_d" },
        markdown = { "vale" },
        typescript = { "eslint_d" },
        typescriptreact = { "eslint_d" },
      }
    end,
  },
  {
    name = "nvim-lightbulb",
    src = gh("kosayoda/nvim-lightbulb"),
    event = "LspAttach",
    config = function()
      require("nvim-lightbulb").setup({
        autocmd = { enabled = true },
        sign = { enabled = false },
        status_text = { enabled = true, text = "󱐋", text_unavailable = "" },
      })
    end,
  },
  {
    name = "lsp-progress.nvim",
    src = gh("linrongbin16/lsp-progress.nvim"),
    event = "LspAttach",
    config = function()
      require("lsp-progress").setup({
        spinner = { "●∙∙", "∙●∙", "∙∙●", "∙●∙" },
        client_format = function(client_name, spinner, series_messages)
          return #series_messages > 0 and ("[" .. client_name .. "] " .. spinner) or nil
        end,
        format = function(messages)
          return #messages > 0 and table.concat(messages) or ""
        end,
      })
    end,
  },
  {
    name = "tiny-inline-diagnostic.nvim",
    src = gh("rachartier/tiny-inline-diagnostic.nvim"),
    event = "LspAttach",
    config = function()
      require("tiny-inline-diagnostic").setup({
        options = {
          break_line = { after = 30, enabled = true },
          multilines = { always_show = true, enabled = true },
          overflow = { mode = "wrap", padding = 10 },
          show_all_diags_on_cursorline = true,
          show_source = { enabled = true },
        },
        preset = "modern",
        transparent_bg = false,
        transparent_cursorline = true,
      })
      vim.diagnostic.config({ virtual_text = false })
    end,
  },
  {
    name = "supermaven-nvim",
    src = gh("supermaven-inc/supermaven-nvim"),
    event = "InsertEnter",
    config = function()
      require("supermaven-nvim").setup({})
    end,
  },
}
