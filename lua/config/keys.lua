local M = {}
local H = {}

function M.setup_plugin_keymaps()
  local my_icons = require("my.icons")
  local my_obsidian_notes = require("my.obsidian.notes")
  local oil = require("oil")
  local snacks_picker = require("snacks.picker")
  local todo_comments = require("todo-comments")
  local which_key = require("which-key")

  which_key.add({
    { "<leader>g", group = "git", icon = { icon = my_icons.git, color = "orange" } },
    { "<leader>gg", ":Git ", desc = "Git Command" },
    { "<leader>gd", ":CodeDiff<cr>", desc = "Live Diff" },
    { "<leader>gD", ":Git difftool -y ", desc = "Diff Against Ref" },
    { "<leader>gb", ":Git blame<cr>", desc = "Blame", mode = { "n", "x" } },
    { "<leader>gl", ":0Gclog<cr>", desc = "File History" },
    { "<leader>gl", ":Gclog<cr>", desc = "Selection History", mode = "x" },
    { "<leader>gL", ":Gclog<cr>", desc = "Repo History" },

    { "<leader>l", ":Lazy<CR>", desc = "Lazy", icon = { icon = my_icons.lazy, color = "blue" } },
    { "<leader>q", ":qa!<cr>", desc = "Quit", icon = { icon = my_icons.close, color = "red" } },
    { "<leader>e", ":e!<cr>", desc = "Reload", icon = { icon = my_icons.reload, color = "purple" } },
    { "<leader>w", ":w!<cr>", desc = "Save", icon = { icon = my_icons.save, color = "green" } },

    -- Make visual-mode `p` behave like builtin `P`: put without clobbering the register (:h v_P).
    { "p", "P", mode = "x" },

    {
      mode = { "n", "x" },
      { "<leader>y", '"+y', desc = "Yank To Clipboard" },
      { "<leader>Y", '"+Y', desc = "Yank Line To Clipboard" },
      { "<leader>p", '"+p', desc = "Put From Clipboard" },
      { "<leader>P", '"+P', desc = "Put From Clipboard Before" },
    },

    { "-", oil.open, desc = "File Explorer (buffer)" },
    { "<esc>", ":nohlsearch<cr>", hidden = true },

    {
      hidden = true,
      { "<leader><C-h>", ":leftabove vsplit<CR>", desc = "New Left Split" },
      { "<leader><C-j>", ":rightbelow split<CR>", desc = "New Bottom Split" },
      { "<leader><C-k>", ":leftabove split<CR>", desc = "New Top Split" },
      { "<leader><C-l>", ":rightbelow vsplit<CR>", desc = "New Right Split" },
    },

    { "<leader>b", group = "buffer" },
    { "<leader>bn", ":enew<cr>", desc = "New Buffer" },
    { "<leader>bd", ":bd!<cr>", desc = "Delete Buffer" },
    { "<leader>bf", function() snacks_picker.buffers() end, desc = "Find Buffers" },
    { "<leader>b/", function() snacks_picker.grep_buffers() end, desc = "Grep Buffers" },

    { "<leader>c", group = "code", icon = my_icons.code .. " " },

    {
      cond = H.diagnostic_is_enabled,
      { "<leader>cd", vim.diagnostic.open_float, desc = "Line Diagnostics" },
      { "]d", H.diagnostic_jump(true), desc = "Next Diagnostic" },
      { "[d", H.diagnostic_jump(false), desc = "Prev Diagnostic" },
      { "]e", H.diagnostic_jump(true, vim.diagnostic.severity.ERROR), desc = "Next Error" },
      { "[e", H.diagnostic_jump(false, vim.diagnostic.severity.ERROR), desc = "Prev Error" },
      { "]w", H.diagnostic_jump(true, vim.diagnostic.severity.WARN), desc = "Next Warning" },
      { "[w", H.diagnostic_jump(false, vim.diagnostic.severity.WARN), desc = "Prev Warning" },
    },

    { "]t", function() todo_comments.jump_next() end, desc = "Next Todo Comment" },
    { "[t", function() todo_comments.jump_prev() end, desc = "Prev Todo Comment" },

    { "<leader>f", group = "find" },
    { "<leader>f:", function() snacks_picker.commands() end, desc = "Find Command" },
    { "<leader>f.", function() snacks_picker.resume() end, desc = "Resume Finding" },
    { "<leader>f/", function() snacks_picker.grep() end, desc = "Find Pattern" },
    { "<leader>f*", function() snacks_picker.grep_word() end, desc = "Find Word Under Cursor", mode = { "n", "x" } },
    { "<leader>fb", function() snacks_picker.buffers() end, desc = "Find Buffers" },
    { "<leader>fc", function() snacks_picker.lazy() end, desc = "Find Lazy Config" },
    {
      "<leader>fd",
      function() snacks_picker.diagnostics() end,
      desc = "Find Diagnostic",
      cond = H.diagnostic_is_enabled,
    },
    { "<leader>ff", function() snacks_picker.files() end, desc = "Find Files" },
    { "<leader>fg", function() snacks_picker.git_status() end, desc = "Find Diff" },
    { "<leader>fh", function() snacks_picker.help() end, desc = "Find Help" },
    { "<leader>fi", function() snacks_picker.icons() end, desc = "Find Icon" },
    {
      "<leader>fl",
      function() snacks_picker.files({ dirs = { vim.fn.stdpath("data") } }) end,
      desc = "Find Plugin Spec",
    },
    { "<leader>fn", function() snacks_picker.notifications() end, desc = "Find Notification" },
    { "<leader>fp", function() snacks_picker.pickers() end, desc = "Find Picker" },
    { "<leader>fr", function() snacks_picker.recent() end, desc = "Find Recent" },
    { "<leader>fv", my_obsidian_notes.find, desc = "Find Notes" },
  })
end

---@param client_id integer
---@param bufnr integer
function M.on_lsp_attach(client_id, bufnr)
  local which_key = require("which-key")

  local client = vim.lsp.get_client_by_id(client_id)
  vim.lsp.completion.enable(true, client_id, bufnr)

  which_key.add({
    buffer = bufnr,

    { "<leader>cj", vim.lsp.buf.incoming_calls, desc = "Incoming Calls" },
    { "<leader>ck", vim.lsp.buf.outgoing_calls, desc = "Outgoing Calls" },
    { "<leader>cs", ":Trouble symbols toggle focus=false<cr>", desc = "LSP Symbols" },
    {
      "<leader>cl",
      "<cmd>Trouble lsp toggle focus=false win.position=right<cr>",
      desc = "LSP Definitions, references, etc.",
    },

    {
      cond = client and function() return client:supports_method("textDocument/prepareTypeHierarchy") end,
      { "<leader>ct", function() vim.lsp.buf.typehierarchy("subtypes") end, desc = "Subtypes" },
      { "<leader>cT", function() vim.lsp.buf.typehierarchy("supertypes") end, desc = "Supertypes" },
    },
  })
end

---@param ft_match string
---@param bufnr integer
function M.on_treesitter_attach(ft_match, bufnr)
  local nvim_treesitter = require("nvim-treesitter")
  local which_key = require("which-key")

  local lang = vim.iter(nvim_treesitter.get_installed()):find(vim.treesitter.language.get_lang(ft_match))
  if not lang then return end

  vim.treesitter.start(bufnr, lang)
  vim.bo[bufnr].syntax = "ON"
  vim.wo[0][0].foldexpr = "v:lua.vim.treesitter.foldexpr()"
  vim.wo[0][0].foldmethod = "expr"

  if not vim.treesitter.query.get(lang, "textobjects") then return end

  if vim.b[bufnr].my_textobject_lang == lang then return end
  vim.b[bufnr].my_textobject_lang = lang

  which_key.add({
    buffer = bufnr,
    mode = { "n", "x", "o" },

    { "]f", function() H.goto_textobject("goto_next_start", "@function.outer") end, desc = "Next Function" },
    { "[f", function() H.goto_textobject("goto_previous_start", "@function.outer") end, desc = "Prev Function" },
    { "]F", function() H.goto_textobject("goto_next_end", "@function.outer") end, desc = "Next Function End" },
    { "[F", function() H.goto_textobject("goto_previous_end", "@function.outer") end, desc = "Prev Function End" },

    { "]a", function() H.goto_textobject("goto_next_start", "@parameter.inner") end, desc = "Next Argument" },
    { "[a", function() H.goto_textobject("goto_previous_start", "@parameter.inner") end, desc = "Prev Argument" },
    { "]A", function() H.goto_textobject("goto_next_end", "@parameter.inner") end, desc = "Next Argument End" },
    { "[A", function() H.goto_textobject("goto_previous_end", "@parameter.inner") end, desc = "Prev Argument End" },

    {
      mode = { "x", "o" },
      { "af", function() H.select_textobject("@function.outer") end, desc = "Function" },
      { "if", function() H.select_textobject("@function.inner") end, desc = "Inner Function" },
      { "ac", function() H.select_textobject("@class.outer") end, desc = "Class" },
      { "ic", function() H.select_textobject("@class.inner") end, desc = "Inner Class" },
      { "aa", function() H.select_textobject("@parameter.outer") end, desc = "Argument" },
      { "ia", function() H.select_textobject("@parameter.inner") end, desc = "Inner Argument" },
    },

    {
      cond = function() return not vim.wo.diff end,
      { "]c", function() H.goto_textobject("goto_next_start", "@class.outer") end, desc = "Next Class" },
      { "[c", function() H.goto_textobject("goto_previous_start", "@class.outer") end, desc = "Prev Class" },
      { "]C", function() H.goto_textobject("goto_next_end", "@class.outer") end, desc = "Next Class End" },
      { "[C", function() H.goto_textobject("goto_previous_end", "@class.outer") end, desc = "Prev Class End" },
    },
  })
end

--- Binds the options-group mapping that only means anything inside a vault note.
---
--- Fired by `ObsidianNoteEnter`, which runs on every `BufEnter` into a note, so this must stay idempotent.
---
---@param bufnr integer
function M.on_obsidian_note_enter(bufnr)
  local my_obsidian_bookmarks = require("my.obsidian.bookmarks")
  local which_key = require("which-key")

  if vim.b[bufnr].my_obsidian_keymaps then return end
  vim.b[bufnr].my_obsidian_keymaps = true

  which_key.add({
    buffer = bufnr,

    {
      "<leader>ov",
      my_obsidian_bookmarks.toggle,
      desc = my_obsidian_bookmarks.desc,
      icon = my_obsidian_bookmarks.icon,
    },
  })
end

function M.setup_toggle_keymaps()
  local snacks_toggle = require("snacks.toggle")
  local which_key = require("which-key")

  which_key.add({ "<leader>o", group = "options", icon = "󰒓" })

  snacks_toggle.option("spell", { name = "Spelling" }):map("<leader>os")
  snacks_toggle.option("wrap", { name = "Wrap" }):map("<leader>ow")
  snacks_toggle.option("relativenumber", { name = "Relative Number" }):map("<leader>oL")
  snacks_toggle.diagnostics():map("<leader>od")
  snacks_toggle.line_number():map("<leader>ol")
  snacks_toggle.option("conceallevel", { off = 0, on = 2, name = "Conceal Level" }):map("<leader>oC")
  snacks_toggle.option("colorcolumn", { off = "", on = "+1", name = "Color Column" }):map("<leader>oc")
  snacks_toggle.option("showtabline", { off = 0, on = 2, name = "Tabline" }):map("<leader>oA")
  snacks_toggle.treesitter():map("<leader>oT")
  snacks_toggle.option("background", { off = "light", on = "dark", name = "Dark Background" }):map("<leader>ob")
  snacks_toggle.dim():map("<leader>oD")
  snacks_toggle.animate():map("<leader>oa")
  snacks_toggle.scroll():map("<leader>oS")
  snacks_toggle
    .new({
      id = "gitsigns",
      name = "Git Signs",
      set = function(state) require("gitsigns").toggle_signs(state) end,
      get = function() return require("gitsigns.config").config.signcolumn end,
    })
    :map("<leader>og")
  snacks_toggle
    .new({
      id = "gitsigns_pr_base",
      name = "Git Signs PR Base",
      set = function(state) require("my.pr_base").set_enabled(state) end,
      get = function() return require("my.pr_base").enabled end,
    })
    :map("<leader>op")
  snacks_toggle
    .new({
      id = "copilot",
      name = "Copilot Suggestions",
      set = function(state) require("copilot.command")[state and "enable" or "disable"]() end,
      get = function() return not require("copilot.client").is_disabled() end,
    })
    :map("<leader>oi")
end

function M.on_grug_far_attach(buffer)
  if vim.b[buffer].my_grug_far_keymaps == true then return end
  vim.b[buffer].my_grug_far_keymaps = true

  local ext = vim.bo[buffer].buftype == "" and vim.fn.expand("%:e")

  ---@type grug.far.OptionsOverride
  local open_opts = {
    transient = true,
    visualSelectionUsage = "auto-detect",
    prefills = { filesFilter = ext and ext ~= "" and ("*." .. ext) or nil },
  }

  local grug_far = require("grug-far")
  local which_key = require("which-key")

  which_key.add({
    buffer = buffer,
    mode = { "n", "x" },
    { "<leader>f%", function() grug_far.open(open_opts) end, desc = "Find and Replace" },
  })
end

function M.on_quick_close_attach(buffer)
  if vim.b[buffer].my_quick_close_keymaps == true then return end
  vim.b[buffer].my_quick_close_keymaps = true

  require("which-key").add({
    { "q", function() vim.cmd("bd! " .. buffer) end, hidden = true, mode = "n" },
  })
end

---@param towards_eof boolean?
---@param severity vim.diagnostic.Severity?
function H.diagnostic_jump(towards_eof, severity)
  local count = towards_eof and 1 or -1
  severity = severity and vim.diagnostic.severity[severity] or nil
  return function() vim.diagnostic.jump({ count = count * vim.v.count1, severity = severity, float = true }) end
end

function H.diagnostic_is_enabled() return vim.diagnostic.is_enabled() end

---@param method "goto_next_start"|"goto_next_end"|"goto_previous_start"|"goto_previous_end"
---@param query string a capture from `textobjects.scm`, e.g. `"@function.outer"`.
function H.goto_textobject(method, query)
  local textobjects_move = require("nvim-treesitter-textobjects.move")
  textobjects_move[method](query, "textobjects")
end

---@param query string a capture from `textobjects.scm`, e.g. `"@parameter.inner"`.
function H.select_textobject(query)
  local textobjects_select = require("nvim-treesitter-textobjects.select")
  textobjects_select.select_textobject(query, "textobjects")
end

M.QUICK_CLOSE_FILETYPES = {
  "checkhealth",
  "dap-float",
  "dbout",
  "gitsigns-blame",
  "grug-far",
  "help",
  "lspinfo",
  "neotest-output-panel",
  "neotest-output",
  "neotest-summary",
  "notify",
  "PlenaryTestPopup",
  "qf",
  "spectre_panel",
  "startuptime",
  "tsplayground",
}

return M
