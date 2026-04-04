local gh = function(repo)
  return "https://github.com/" .. repo
end

return {
  {
    name = "gitsigns.nvim",
    src = gh("lewis6991/gitsigns.nvim"),
    event = "BufReadPre",
    config = function()
      require("gitsigns").setup({
        preview_config = { border = "rounded", relative = "cursor", style = "minimal" },
        signs = {
          add = { text = "+" },
          change = { text = "~" },
          changedelete = { text = "~" },
          delete = { text = "_" },
          topdelete = { text = "‾" },
        },
        on_attach = function(bufnr)
          local gs = package.loaded.gitsigns
          local map = function(mode, lhs, rhs, desc)
            vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, desc = desc, expr = desc == "Previous hunk" or desc == "Next hunk", silent = true })
          end

          map("n", "<leader>gD", function() gs.diffthis("~") end, "Git diff against last commit")
          map("n", "<leader>gR", gs.reset_buffer, "Git reset buffer")
          map("n", "<leader>gS", gs.stage_buffer, "Git stage buffer")
          map("n", "<leader>gb", function() gs.blame_line({ full = false }) end, "Git blame line")
          map("n", "<leader>gd", gs.diffthis, "Git diff against index")
          map("n", "<leader>gp", gs.preview_hunk, "Preview hunk")
          map("n", "<leader>gr", gs.reset_hunk, "Reset hunk")
          map("n", "<leader>gs", gs.stage_hunk, "Stage hunk")
          map("n", "<leader>gu", gs.undo_stage_hunk, "Undo stage hunk")
          map("n", "<leader>tb", gs.toggle_current_line_blame, "Toggle blame")
          map("n", "<leader>td", gs.toggle_deleted, "Toggle deleted")
          map({ "n", "v" }, "[c", function()
            if vim.wo.diff then
              return "[c"
            end
            vim.schedule(gs.prev_hunk)
            return "<Ignore>"
          end, "Previous hunk")
          map({ "n", "v" }, "]c", function()
            if vim.wo.diff then
              return "]c"
            end
            vim.schedule(gs.next_hunk)
            return "<Ignore>"
          end, "Next hunk")
          vim.keymap.set({ "o", "x" }, "ih", ":<C-U>Gitsigns select_hunk<CR>", { buffer = bufnr, desc = "Select hunk" })
        end,
      })
    end,
  },
  {
    name = "diffview.nvim",
    src = gh("sindrets/diffview.nvim"),
  },
  {
    name = "neogit",
    src = gh("TimUntersberger/neogit"),
    deps = { "diffview.nvim" },
    cmd = { "Neogit" },
    config = function()
      require("neogit").setup({
        integrations = { snacks = true },
        kind = "vsplit",
        mappings = { commit_editor = { ["<C-n>"] = "NextMessage", ["<C-p>"] = "PrevMessage" } },
        signs = {
          hunk = { "", "" },
          item = { "", "" },
          section = { "", "" },
        },
      })
    end,
  },
  {
    name = "crates.nvim",
    src = gh("saecki/crates.nvim"),
    ft = { "toml" },
    config = function()
      require("crates").setup({})
    end,
  },
}
