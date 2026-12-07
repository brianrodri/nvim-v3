return {
  {
    "tpope/vim-fugitive",
    cmd = { "Git", "Gclog", "Gllog", "Gdiffsplit", "Gvdiffsplit", "Gread", "Gwrite" },
  },

  {
    -- Used only for its live view of the working tree while agents edit; branch diffs go through gitsigns/fugitive.
    "esmuellert/codediff.nvim",
    cmd = "CodeDiff",
    opts = {
      keymaps = {
        view = {
          -- The defaults collide with `<leader>b`/`<leader>e`, the old `<leader>h` hunk letters, and the `gc` operator.
          toggle_explorer = "<leader>ge",
          focus_explorer = "<leader>gE",
          stage_hunk = "<leader>gha",
          unstage_hunk = "<leader>ghu",
          discard_hunk = "<leader>ghd",
          toggle_compact = "gC",
        },
      },
    },
  },

  {
    "lewis6991/gitsigns.nvim",
    event = "BufWinEnter",
    opts = {
      attach_to_untracked = true,
      on_attach = function(bufnr)
        require("config.keys").on_gitsigns_attach(bufnr)
        if require("my.pr_base").enabled then require("my.pr_base").apply(bufnr) end
      end,
    },
  },

  {
    "smnatale/remark.nvim",
    opts = {},
  },
}
