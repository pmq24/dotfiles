return {
  "sindrets/diffview.nvim",
  cmd = {
    "DiffviewOpen",
    "DiffviewClose",
    "DiffviewToggleFiles",
    "DiffviewFocusFiles",
    "DiffviewRefresh",
    "DiffviewFileHistory",
  },
  keys = {
    { "<leader>gd", "<CMD>DiffviewOpen<CR>", desc = "Diffview: Open" },
    { "<leader>gm", "<CMD>DiffviewOpen origin/main...HEAD<CR>", desc = "Diffview: Diff against main" },
    { "<leader>gD", "<CMD>DiffviewClose<CR>", desc = "Diffview: Close" },
    { "<leader>gh", "<CMD>DiffviewFileHistory %<CR>", desc = "Diffview: Current file history" },
    { "<leader>gH", "<CMD>DiffviewFileHistory<CR>", desc = "Diffview: Branch history" },
  },
  dependencies = {
    "nvim-tree/nvim-web-devicons",
  },
  init = function()
    vim.opt.diffopt:append({ "algorithm:histogram", "indent-heuristic", "linematch:60" })
  end,
}
