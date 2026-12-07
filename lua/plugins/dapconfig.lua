---@param widget "frames"|"scopes"
local function dap_centered_widget(widget)
  local dap_ui_widgets = require("dap.ui.widgets")
  dap_ui_widgets.centered_float(dap_ui_widgets[widget])
end

---@module "lazy"
---@type LazySpec
return {
  {
    "mfussenegger/nvim-dap",
    dependencies = {
      "nvim-neotest/nvim-nio",
      { "rcarriga/nvim-dap-ui", opts = {} },
      {
        "folke/which-key.nvim",
        opts_extend = { "spec" },
        opts = {
          spec = {
            { "<leader>d", group = "debug" },
            { "<leader>dg", function() require("dap").continue() end, desc = "Start/Resume" },
            { "<leader>d.", function() require("dap").run_last() end, desc = "Restart" },
            { "<leader>db", function() require("dap").toggle_breakpoint() end, desc = "Toggle Breakpoint" },
            { "<leader>du", function() require("dapui").toggle() end, desc = "Toggle UI" },
            { "<leader>dl", function() require("dap").step_over() end, desc = "Step Over" },
            { "<leader>dj", function() require("dap").step_into() end, desc = "Step Into" },
            { "<leader>dk", function() require("dap").step_out() end, desc = "Step Out" },
            { "<leader>dr", function() require("dap").repl.toggle() end, desc = "Toggle REPL" },
            {
              "<leader>dK",
              function() require("dap.ui.widgets").hover() end,
              desc = "Show Hover",
              mode = { "n", "v" },
            },
            {
              "<leader>dp",
              function() require("dap.ui.widgets").preview() end,
              desc = "Show Preview",
              mode = { "n", "v" },
            },
            { "<leader>df", function() dap_centered_widget("frames") end, desc = "Show Frames" },
            { "<leader>ds", function() dap_centered_widget("scopes") end, desc = "Show Scopes" },
          },
        },
      },
    },
  },
}
