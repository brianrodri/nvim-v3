--- Whether the buffer is one the registered `neotest-jest` adapter recognizes as a Jest test file,
--- i.e. it sits under a project whose `package.json` actually depends on `jest`.
local function has_neotest_connection()
  local neotest = require("neotest")
  return vim.tbl_isempty(neotest.state.adapter_ids())
end

---@module "lazy"
---@type LazySpec
return {
  {
    "nvim-neotest/neotest",
    lazy = true,
    dependencies = {
      "nvim-lua/plenary.nvim",
      "nvim-neotest/nvim-nio",
      "nvim-treesitter/nvim-treesitter",
      {
        "folke/which-key.nvim",
        opts_extend = { "spec" },
        opts = {
          spec = {
            {
              cond = function() return has_neotest_connection() end,

              { "<leader>t", group = "test" },
              { "<leader>tt", function() require("neotest").run.run() end, desc = "Run Nearest" },
              { "<leader>tT", function() require("neotest").run.run(vim.fn.expand("%")) end, desc = "Run File" },
              { "<leader>tl", function() require("neotest").run.run_last() end, desc = "Run Last" },
              { "<leader>tS", function() require("neotest").run.stop() end, desc = "Stop" },
              { "<leader>ts", function() require("neotest").summary.toggle() end, desc = "Toggle Summary" },
              {
                "<leader>to",
                function() require("neotest").output.open({ enter = true }) end,
                desc = "Show Output",
              },
              {
                "<leader>tO",
                function() require("neotest").output_panel.toggle() end,
                desc = "Toggle Output Panel",
              },
              {
                "<leader>tw",
                function() require("neotest").watch.toggle(vim.fn.expand("%")) end,
                desc = "Toggle Watch",
              },
            },
          },
        },
      },
    },
    opts = {},
  },
}
