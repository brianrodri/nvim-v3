return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      ["ruby_lsp"] = true,
      sorbet = {
        cmd = { "bundle", "exec", "srb", "typecheck", "--lsp", "@sorbet/lsp-config" },
        -- Only attach in projects that ship editor flags for Sorbet; elsewhere `srb` would fail to start.
        root_dir = function(bufnr, on_dir)
          local root = vim.fs.root(bufnr, "Gemfile")
          if root and vim.uv.fs_stat(root .. "/sorbet/lsp-config") then on_dir(root) end
        end,
      },
    },
  },

  {
    "nvim-treesitter/nvim-treesitter",
    opts = { auto_install = { "ruby" } },
    opts_extend = { "auto_install" },
  },

  {
    "stevearc/conform.nvim",
    opts = { formatters_by_ft = { ruby = { "prettier" } } },
  },

  {
    "nvim-neotest/neotest",
    dependencies = { "zidhuss/neotest-minitest" },
    opts = function(_, opts)
      opts.adapters = opts.adapters or {}
      table.insert(
        opts.adapters,
        require("neotest-minitest")({
          -- Neovim drops $VIM from pty jobs; minitest-reporters needs it to fall back to the stock reporter the adapter parses.
          test_cmd = { "env", "VIM=" .. vim.env.VIM, "bundle", "exec", "ruby", "-Itest" },
        })
      )
      return opts
    end,
  },
}
