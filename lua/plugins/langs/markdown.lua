local my_icons = require("my.icons")
local my_obsidian_bookmarks = require("my.obsidian.bookmarks")
local my_obsidian_links = require("my.obsidian.links")
local my_obsidian_notes = require("my.obsidian.notes")
local my_prefs = require("my.obsidian.opts")

--- Binds the vault mappings that act on the note under the cursor.
---
--- Runs on every `BufEnter` into a note, so this must stay idempotent.
---
---@param note obsidian.Note
local function add_note_keymaps(note)
  local bufnr = note.bufnr
  if not bufnr or vim.b[bufnr].my_vault_keymaps then return end
  vim.b[bufnr].my_vault_keymaps = true

  require("which-key").add({
    buffer = bufnr,

    { "<leader>vj", my_obsidian_links.make_narrower, desc = "Make Narrower Note" },
    { "<leader>vk", my_obsidian_links.make_broader, desc = "Make Broader Note" },
    { "<leader>vJ", my_obsidian_links.pick_narrower, desc = "Pick Narrower Note" },
    { "<leader>vK", my_obsidian_links.pick_broader, desc = "Pick Broader Note" },
  })
end

return {
  {
    "MeanderingProgrammer/render-markdown.nvim",
    dependencies = { "nvim-treesitter/nvim-treesitter", "nvim-mini/mini.nvim" },
    ---@module 'render-markdown'
    ---@type render.md.UserConfig
    opts = { file_types = { "markdown", "codecompanion" } },
  },

  {
    "obsidian-nvim/obsidian.nvim",
    dependencies = {
      {
        "folke/which-key.nvim",
        opts_extend = { "spec" },
        opts = {
          spec = {
            { "<leader>v", group = "vault", icon = { icon = my_icons.vault .. " ", color = "purple" } },
            { "<leader>vn", my_obsidian_notes.new, desc = "New Note" },
            { "<leader>vN", my_obsidian_notes.new_untitled, desc = "New Untitled Note" },
            { "<leader>v/", my_obsidian_notes.grep, desc = "Grep Notes" },
            { "<leader>vf", my_obsidian_notes.find, desc = "Find Notes" },
            { "<leader>vt", my_obsidian_notes.open_daily, desc = "Daily Note" },
            { "<leader>vv", my_obsidian_bookmarks.open, desc = "Open Bookmark" },
            { "<leader>va", my_obsidian_bookmarks.append, desc = "Append To Bookmark" },
          },
        },
      },
    },
    ---@module 'obsidian'
    ---@type obsidian.config
    opts = {
      legacy_commands = false, -- TODO: Remove this setting in 4.0.0 release

      workspaces = {
        {
          name = "vault",
          path = "~/Documents/vault",
          ---@type {}
          overrides = {
            notes_subdir = "01-inbox",
            new_notes_location = "notes_subdir",
            attachments = { folder = "99-meta/attachments" },
            daily_notes = { folder = "02-periodic/01-daily" },
            unique_note = { folder = "01-inbox" },
          },
        },
      },

      ui = { enable = false },
      picker = { name = "snacks.picker" },
      -- Registers the `obsidian_files` / `obsidian_grep` snacks sources, which are opt-in.
      callbacks = {
        post_setup = function() require("obsidian.picker.snacks").setup() end,
        enter_note = add_note_keymaps,
      },
      daily_notes = { enabled = true, workdays_only = false },
      unique_note = { enabled = true, format = my_prefs.generate_note_id },
      note_id_func = my_prefs.resolve_note_id,

      frontmatter = {
        func = my_prefs.sanitize_frontmatter,
        sort = {
          "title",
          "status",
          "priority",
          "scheduled",
          "dateCreated",
          "dateModified",
          "startDate",
          "id",
          "aliases",
          "kind",
          "tags",
        },
      },
    },
  },
}
