return {
  { "tpope/vim-sleuth" },

  {
    "kylechui/nvim-surround",
    event = "VeryLazy",
    ---@module "nvim-surround"
    ---@type user_options
    opts = { move_cursor = "sticky" },
  },

  {
    "nvim-treesitter/nvim-treesitter-textobjects",
    branch = "main",
    event = "VeryLazy",
    dependencies = { "nvim-treesitter/nvim-treesitter" },
    opts = { move = { set_jumps = true } },
  },

  {
    "nvim-mini/mini.operators",
    event = "VeryLazy",
    opts = {
      exchange = { prefix = "gs", reindent_linewise = true },
      evaluate = { prefix = "" },
      multiply = { prefix = "" },
      replace = { prefix = "" },
      sort = { prefix = "" },
    },
  },

  {
    "ThePrimeagen/refactoring.nvim",
    lazy = true,
    dependencies = {
      "lewis6991/async.nvim",
      {
        "folke/which-key.nvim",
        opts_extend = { "spec" },
        opts = {
          spec = {
            {
              mode = { "n", "x" },
              { "<leader>r", group = "refactor" },
              { "<leader>rs", function() require("refactoring").select_refactor() end, desc = "Select Refactor" },
              {
                expr = true,
                { "<leader>ri", function() return require("refactoring").inline_var() end, desc = "Inline Variable" },
                { "<leader>rx", function() return require("refactoring").extract_var() end, desc = "Extract Variable" },
                {
                  "<leader>rf",
                  function() return require("refactoring").extract_func() end,
                  desc = "Extract Function",
                },
                {
                  "<leader>rF",
                  function() return require("refactoring").extract_func_to_file() end,
                  desc = "Extract Function To File",
                },
              },
            },
          },
        },
      },
    },
    opts = {},
  },

  {
    "MagicDuck/grug-far.nvim",
    ---@module "grug"
    ---@type grug.far.OptionsOverride
    opts = { headerMaxWidth = 80 },
  },
}
