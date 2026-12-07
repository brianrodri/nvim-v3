--- Binds the test mappings in a buffer that a registered adapter recognizes as a test file.
---
--- Runs every time neotest focuses the file, so this must stay idempotent.
---
---@param bufnr integer
local function add_test_keymaps(bufnr)
  if vim.b[bufnr].my_neotest_keymaps then return end
  vim.b[bufnr].my_neotest_keymaps = true

  require("which-key").add({
    buffer = bufnr,

    { "<leader>t", group = "test" },
    { "<leader>tt", function() require("neotest").run.run() end, desc = "Run Nearest" },
    { "<leader>tT", function() require("neotest").run.run(vim.fn.expand("%")) end, desc = "Run File" },
    { "<leader>tl", function() require("neotest").run.run_last() end, desc = "Run Last" },
    { "<leader>tS", function() require("neotest").run.stop() end, desc = "Stop" },
    { "<leader>ts", function() require("neotest").summary.toggle() end, desc = "Toggle Summary" },
    { "<leader>to", function() require("neotest").output.open({ enter = true }) end, desc = "Show Output" },
    { "<leader>tO", function() require("neotest").output_panel.toggle() end, desc = "Toggle Output Panel" },
    { "<leader>tw", function() require("neotest").watch.toggle(vim.fn.expand("%")) end, desc = "Toggle Watch" },
  })
end

--- Asks each configured adapter whether the buffer is one of its test files, without starting neotest's client.
---
--- The client only starts on first use, and starting it eagerly would run a full test discovery in every project.
---
---@param bufnr integer
local function detect_test_file(bufnr)
  if vim.b[bufnr].my_neotest_keymaps or vim.bo[bufnr].buftype ~= "" then return end
  local path = vim.api.nvim_buf_get_name(bufnr)
  if path == "" or not vim.uv.fs_stat(path) then return end

  require("nio").run(function()
    for _, adapter in ipairs(require("neotest.config").adapters) do
      local ok, is_test_file = pcall(adapter.is_test_file, path)
      if ok and is_test_file then
        vim.schedule(function()
          if vim.api.nvim_buf_is_valid(bufnr) then add_test_keymaps(bufnr) end
        end)
        return
      end
    end
  end)
end

---@module "lazy"
---@type LazySpec
return {
  {
    "nvim-neotest/neotest",
    -- Loaded early so test files get their mappings as soon as they open.
    event = "VeryLazy",
    dependencies = {
      "nvim-lua/plenary.nvim",
      "nvim-neotest/nvim-nio",
      "nvim-treesitter/nvim-treesitter",
    },
    opts = {},
    config = function(_, opts)
      require("neotest").setup(opts)

      vim.api.nvim_create_autocmd("BufEnter", {
        group = vim.api.nvim_create_augroup("MyNeotestKeyBindings", { clear = true }),
        desc = "Bind the test mappings in buffers a neotest adapter recognizes as test files",
        callback = function(ev) detect_test_file(ev.buf) end,
      })
      -- `VeryLazy` fires after the files given on the command line are already open.
      for _, bufnr in ipairs(vim.api.nvim_list_bufs()) do
        if vim.api.nvim_buf_is_loaded(bufnr) then detect_test_file(bufnr) end
      end
    end,
  },
}
