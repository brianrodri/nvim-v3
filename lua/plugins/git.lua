local my_icons = require("my.icons")

---@param global boolean whether to change the base of all buffers.
local function pick_gitsigns_branch(global)
  local gitsigns = require("gitsigns")
  local snacks_picker = require("snacks.picker")

  snacks_picker.pick({
    all = true,
    finder = "git_branches",
    format = "git_branch",
    preview = "git_log",
    title = "Change Base " .. my_icons.change_base .. " ",
    confirm = function(picker, item)
      picker:close()
      if not item then return end
      local ref = item.branch or item.commit
      if ref then gitsigns.change_base(ref, global) end
    end,
  })
end

---@param bufnr integer
local function add_gitsigns_keymaps(bufnr)
  local gitsigns = require("gitsigns")
  local which_key = require("which-key")

  which_key.add({
    buffer = bufnr,

    { "[h", function() gitsigns.nav_hunk("prev") end, desc = "Previous Hunk" },
    { "[H", function() gitsigns.nav_hunk("first") end, desc = "First Hunk" },
    { "]h", function() gitsigns.nav_hunk("next") end, desc = "Next Hunk" },
    { "]H", function() gitsigns.nav_hunk("last") end, desc = "Final Hunk" },
    { "ih", function() gitsigns.select_hunk() end, desc = "Select Hunk", mode = "no" },

    { "<leader>gh", group = "hunk", icon = { icon = my_icons.hunk .. " ", color = "purple" } },
    { "<leader>gha", function() gitsigns.stage_hunk() end, desc = "Stage Hunk" },
    { "<leader>ghA", function() gitsigns.stage_buffer() end, desc = "Stage Buffer" },
    { "<leader>ghd", function() gitsigns.reset_hunk() end, desc = "Reset Hunk" },
    {
      mode = "x",
      {
        "<leader>gha",
        function() gitsigns.stage_hunk({ vim.fn.line("."), vim.fn.line("v") }) end,
        desc = "Stage Lines",
      },
      {
        "<leader>ghd",
        function() gitsigns.reset_hunk({ vim.fn.line("."), vim.fn.line("v") }) end,
        desc = "Reset Lines",
      },
    },
    { "<leader>ghD", function() gitsigns.reset_buffer() end, desc = "Reset Buffer" },
    { "<leader>ghv", function() gitsigns.preview_hunk_inline() end, desc = "Preview Hunk (Inline)" },
    { "<leader>ghV", function() gitsigns.preview_hunk() end, desc = "Preview Hunk" },
    { "<leader>ghb", function() pick_gitsigns_branch(true) end, desc = "Change Base (Global)" },
    { "<leader>ghB", function() pick_gitsigns_branch(false) end, desc = "Change Base (Buffer)" },
  })
end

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
        add_gitsigns_keymaps(bufnr)
        if require("my.pr_base").enabled then require("my.pr_base").apply(bufnr) end
      end,
    },
  },

  {
    "smnatale/remark.nvim",
    opts = {},
    dependencies = {
      {
        "folke/which-key.nvim",
        opts_extend = { "spec" },
        opts = {
          spec = {
            { "<leader>gr", group = "review" },
            { "<leader>grr", ":RemarkComment<cr>", desc = "Comment", mode = { "n", "x" } },
            { "<leader>grR", ":RemarkComment!<cr>", desc = "Comment On File" },
            { "<leader>grf", ":RemarkComments<cr>", desc = "Find Comments" },
            { "<leader>gre", ":RemarkEdit<cr>", desc = "Edit Comment" },
            { "<leader>grd", ":RemarkDelete<cr>", desc = "Delete Comment" },
            { "<leader>grD", ":RemarkClear<cr>", desc = "Clear Review" },
            { "<leader>grn", ":RemarkStart<cr>", desc = "New Review" },
            { "<leader>gry", ":RemarkDone<cr>", desc = "Copy Review" },
            { "<leader>grv", ":RemarkView<cr>", desc = "View Review" },
            { "<leader>grp", ":RemarkExport github<cr>", desc = "Export To GitHub" },
            { "<leader>grq", ":RemarkExport quickfix<cr>", desc = "Export To Quickfix" },
          },
        },
      },
    },
  },
}
