local my_icons = require("my.icons")

return {
  {
    "folke/trouble.nvim",
    event = "VeryLazy",
    dependencies = {
      {
        "folke/which-key.nvim",
        opts_extend = { "spec" },
        opts = {
          spec = {
            { "<leader>x", group = "trouble", icon = { icon = my_icons.trouble, color = "red" } },
            { "<leader>xt", ":Trouble todo toggle<cr>", desc = "Todo Comments" },
            { "<leader>xT", ":Trouble todo toggle filter.buf=0<cr>", desc = "Todo Comments" },
            { "<leader>xq", ":Trouble quickfix toggle<cr>", desc = "Quickfix List" },
            { "<leader>xl", ":Trouble loclist toggle<cr>", desc = "Location List" },
            {
              cond = function() return vim.diagnostic.is_enabled() end,
              { "<leader>xx", ":Trouble diagnostics toggle<cr>", desc = "Diagnostics" },
              { "<leader>xX", ":Trouble diagnostics toggle filter.buf=0<cr>", desc = "Buffer Diagnostics" },
            },
          },
        },
      },
    },
    ---@module "trouble"
    ---@type trouble.Config
    opts = {
      modes = {
        qflist = { auto_open = true, auto_close = true },
        lsp = { win = { position = "right" } },
      },
    },
  },

  {
    "folke/todo-comments.nvim",
    dependencies = { "nvim-lua/plenary.nvim" },
    event = { "BufReadPost", "BufNewFile", "BufWritePre" },
    opts = {
      highlight = {
        pattern = [[.*<((KEYWORDS)%(\([^)]*\))?)\s*:]],
      },
      search = {
        pattern = [[\b(KEYWORDS)(\([^)]*\))?:]],
      },
    },
  },
}
