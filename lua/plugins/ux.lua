return {
  {
    "folke/which-key.nvim",
    opts = { preset = "helix" },
    dependencies = { "nvim-mini/mini.icons" },
    lazy = false,
    config = true,
  },

  {
    "nvim-mini/mini.icons",
    version = false,
    lazy = false,
    priority = 100,
    config = function(_, opts)
      local mini_icons = require("mini.icons")
      mini_icons.setup(opts)
      mini_icons.mock_nvim_web_devicons()
    end,
  },

  {
    "folke/noice.nvim",
    opts = {
      lsp = {
        override = {
          ["vim.lsp.util.convert_input_to_markdown_lines"] = true,
          ["vim.lsp.util.stylize_markdown"] = true,
        },
      },
      presets = {
        inc_rename = true,
        lsp_doc_border = true,
      },
      views = { cmdline_input = { size = { max_width = 80 } } },
    },
    dependencies = {
      "MunifTanjim/nui.nvim",
      "nvim-mini/mini.notify",
      {
        "folke/which-key.nvim",
        opts_extend = { "spec" },
        opts = {
          spec = {
            { "<leader>n", group = "notice", icon = { icon = require("my.icons").noice .. " ", color = "red" } },
            { "<leader>nl", function() require("noice").cmd("last") end, desc = "Last Message" },
            { "<leader>nh", function() require("noice").cmd("history") end, desc = "Message History" },
            { "<leader>na", function() require("noice").cmd("all") end, desc = "All Messages" },
            { "<leader>nd", function() require("noice").cmd("dismiss") end, desc = "Dismiss All" },
            { "<leader>n/", function() require("noice").cmd("pick") end, desc = "Search Messages" },
          },
        },
      },
      {
        "nvim-treesitter/nvim-treesitter",
        opts = { auto_install = { "regex", "bash" } },
        opts_extend = { "auto_install" },
      },
    },
  },

  {
    "onsails/lspkind.nvim",
    opts = { mode = "symbol_text" },
  },

  {
    "folke/snacks.nvim",
    dependencies = {
      {
        "nvim-treesitter/nvim-treesitter",
        opts = {
          auto_install = { "css", "html", "javascript", "latex", "scss", "svelte", "tsx", "typst", "vue" },
        },
        opts_extend = { "auto_install" },
      },
    },
  },
}
