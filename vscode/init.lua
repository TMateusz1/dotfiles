vim.g.mapleader = " "
vim.g.maplocalleader = " "
for _, p in ipairs({ "node", "perl", "python3", "ruby" }) do
  vim.g["loaded_" .. p .. "_provider"] = 0
end

local opt = vim.opt
opt.ignorecase = true
opt.smartcase = true
opt.hlsearch = true
opt.incsearch = true
opt.scrolloff = 8
opt.sidescrolloff = 8
opt.virtualedit = "block"
opt.timeoutlen = 300
opt.clipboard = "unnamedplus"
opt.undofile = false
opt.swapfile = false

-- Reuse plugins and Treesitter parsers installed by `mise run global:nvim-setup`.
local data = vim.fn.stdpath("data")
local site = data .. "/site"
local lazypath = data .. "/lazy/lazy.nvim"
opt.rtp:prepend(site)

if vim.uv.fs_stat(lazypath) then
  opt.rtp:prepend(lazypath)
  require("lazy").setup({
    {
      "nvim-treesitter/nvim-treesitter",
      branch = "main",
      lazy = false,
      config = function()
        -- Parsers and queries only; VS Code owns syntax highlighting, indent and folding.
        require("nvim-treesitter").setup({ install_dir = site })
      end,
    },

    {
      "nvim-treesitter/nvim-treesitter-textobjects",
      branch = "main",
      event = "VeryLazy",
      opts = { move = { set_jumps = true } },
      config = function(_, opts)
        require("nvim-treesitter-textobjects").setup(opts)
        local move = require("nvim-treesitter-textobjects.move")
        local function ts_map(lhs, fn, query, desc)
          vim.keymap.set({ "n", "x", "o" }, lhs, function()
            move[fn](query, "textobjects")
          end, { desc = desc })
        end
        ts_map("]f", "goto_next_start", "@function.outer", "Next function start")
        ts_map("[f", "goto_previous_start", "@function.outer", "Prev function start")
        ts_map("]F", "goto_next_end", "@function.outer", "Next function end")
        ts_map("[F", "goto_previous_end", "@function.outer", "Prev function end")
        ts_map("]c", "goto_next_start", "@class.outer", "Next class start")
        ts_map("[c", "goto_previous_start", "@class.outer", "Prev class start")
        ts_map("]C", "goto_next_end", "@class.outer", "Next class end")
        ts_map("[C", "goto_previous_end", "@class.outer", "Prev class end")
        ts_map("]a", "goto_next_start", "@parameter.inner", "Next parameter")
        ts_map("[a", "goto_previous_start", "@parameter.inner", "Prev parameter")
      end,
    },

    {
      "nvim-mini/mini.ai",
      event = "VeryLazy",
      dependencies = { "nvim-mini/mini.extra" },
      opts = function()
        local ai = require("mini.ai")
        return {
          n_lines = 500,
          custom_textobjects = {
            o = ai.gen_spec.treesitter({
              a = { "@block.outer", "@conditional.outer", "@loop.outer" },
              i = { "@block.inner", "@conditional.inner", "@loop.inner" },
            }),
            f = ai.gen_spec.treesitter({ a = "@function.outer", i = "@function.inner" }),
            c = ai.gen_spec.treesitter({ a = "@class.outer", i = "@class.inner" }),
            t = { "<([%p%w]-)%f[^<%w][^<>]->.-</%1>", "^<.->().*()</[^/]->$" },
            d = { "%f[%d]%d+" },
            e = {
              { "%u[%l%d]+%f[^%l%d]", "%f[%S][%l%d]+%f[^%l%d]", "%f[%P][%l%d]+%f[^%l%d]", "^[%l%d]+%f[^%l%d]" },
              "^().*()$",
            },
            g = require("mini.extra").gen_ai_spec.buffer(),
            u = ai.gen_spec.function_call(),
            U = ai.gen_spec.function_call({ name_pattern = "[%w_]" }),
          },
        }
      end,
    },
    { "nvim-mini/mini.extra", lazy = true, opts = {} },

    {
      "nvim-mini/mini.surround",
      keys = {
        { "gsa", mode = { "n", "x" }, desc = "Add surrounding" },
        { "gsd", desc = "Delete surrounding" },
        { "gsf", desc = "Find right surrounding" },
        { "gsF", desc = "Find left surrounding" },
        { "gsh", desc = "Highlight surrounding" },
        { "gsr", desc = "Replace surrounding" },
        { "gsn", desc = "Update n_lines" },
      },
      opts = {
        mappings = {
          add = "gsa",
          delete = "gsd",
          find = "gsf",
          find_left = "gsF",
          highlight = "gsh",
          replace = "gsr",
          update_n_lines = "gsn",
        },
      },
    },

    {
      "nvim-mini/mini.bracketed",
      event = "VeryLazy",
      opts = {
        buffer = { suffix = "" },
        comment = { suffix = "" },
        diagnostic = { suffix = "" },
        file = { suffix = "" },
        treesitter = { suffix = "" },
        indent = { suffix = "" },
      },
    },

    {
      "Wansmer/treesj",
      dependencies = { "nvim-treesitter/nvim-treesitter" },
      cmd = { "TSJToggle", "TSJSplit", "TSJJoin" },
      keys = { { "gS", "<cmd>TSJToggle<cr>", desc = "Split/join" } },
      opts = { use_default_keymaps = false, max_join_length = 120 },
    },

    {
      "folke/flash.nvim",
      event = "VeryLazy",
      opts = { modes = { search = { enabled = false }, char = { enabled = true, jump_labels = true } } },
      -- stylua: ignore
      keys = {
        { "s", mode = { "n", "x", "o" }, function() require("flash").jump() end, desc = "Flash" },
        { "S", mode = { "n", "x", "o" }, function() require("flash").treesitter() end, desc = "Flash treesitter" },
        { "r", mode = "o", function() require("flash").remote() end, desc = "Remote flash" },
        { "R", mode = { "o", "x" }, function() require("flash").treesitter_search() end, desc = "Treesitter search" },
      },
    },
  }, {
    root = data .. "/lazy",
    lockfile = vim.fn.expand("~/.config/nvim/lazy-lock.json"),
    install = { missing = false },
    change_detection = { enabled = false },
    checker = { enabled = false },
    rocks = { enabled = false },
    -- Keep vscode-neovim's injected runtimepath and ~/.local/share/nvim/site intact.
    performance = { rtp = { reset = false } },
  })
end

local ok_vscode, vscode = pcall(require, "vscode")
local map = vim.keymap.set

map("n", "<Esc>", "<cmd>nohlsearch<cr>", { silent = true, desc = "Clear search highlight" })
map("x", "<", "<gv")
map("x", ">", ">gv")
map("n", "n", "nzzzv", { desc = "Next match" })
map("n", "N", "Nzzzv", { desc = "Prev match" })

for lhs, dir in pairs({ j = "down", k = "up" }) do
  map({ "n", "x" }, lhs, function()
    if vim.v.count > 0 then
      return lhs
    end
    if not ok_vscode then
      return "g" .. lhs
    end
    local mode = vim.fn.mode()
    if mode == "n" then
      vscode.action("cursorMove", { args = { { to = dir, by = "wrappedLine", value = 1 } } })
      return "<Ignore>"
    elseif mode == "v" then
      vscode.action("cursorMove", { args = { { to = dir, by = "wrappedLine", value = 1, select = true } } })
      return "<Ignore>"
    end
    return lhs
  end, { expr = true, silent = true })
end

if ok_vscode then
  local function action(cmd, opts)
    return function()
      vscode.action(cmd, opts)
    end
  end

  local function toggle_pin()
    vscode.eval_async([[
      const tab = vscode.window.tabGroups.activeTabGroup?.activeTab;
      await vscode.commands.executeCommand(
        tab?.isPinned ? "workbench.action.unpinEditor" : "workbench.action.pinEditor"
      );
    ]])
  end

  -- Update TextEditor.options.lineNumbers in memory so tracked settings.json stays clean.
  vim.g.relativenumber = true
  local function set_line_numbers(relative)
    local style = relative and 2 or 1
    vscode.eval_async(
      ("for (const e of vscode.window.visibleTextEditors) { if (e.document.uri.scheme !== 'output') e.options.lineNumbers = %d; }"):format(
        style
      )
    )
  end

  local function toggle_relative_numbers()
    vim.g.relativenumber = not vim.g.relativenumber
    set_line_numbers(vim.g.relativenumber and vim.fn.mode() ~= "i")
  end

  vim.api.nvim_create_user_command("ToggleRelativeNumber", toggle_relative_numbers, {})

  -- General & windows
  map("n", "<leader>wv", action("workbench.action.splitEditorRight"), { desc = "Split vertical" })
  map("n", "<leader>wx", action("workbench.action.splitEditorDown"), { desc = "Split horizontal" })
  map("n", "<leader>wd", action("workbench.action.closeEditorsInGroup"), { desc = "Close window" })
  map("n", "<leader>wo", action("workbench.action.closeEditorsInOtherGroups"), { desc = "Close other windows" })
  map("n", "<leader>w=", action("workbench.action.evenEditorWidths"), { desc = "Equalize windows" })
  map("n", "<leader>wH", action("workbench.action.moveActiveEditorGroupLeft"), { desc = "Move window left" })
  map("n", "<leader>wJ", action("workbench.action.moveActiveEditorGroupDown"), { desc = "Move window down" })
  map("n", "<leader>wK", action("workbench.action.moveActiveEditorGroupUp"), { desc = "Move window up" })
  map("n", "<leader>wL", action("workbench.action.moveActiveEditorGroupRight"), { desc = "Move window right" })
  map("n", "<leader>fn", action("workbench.action.files.newUntitledFile"), { desc = "New file" })
  map("n", "<leader>.", action("workbench.action.files.newUntitledFile"), { desc = "Scratch buffer" })
  map("n", "<leader>l", action("workbench.view.extensions"), { desc = "Extensions" })
  map("n", "<leader>?", action("workbench.action.openGlobalKeybindings"), { desc = "Keybindings" })

  -- Files, explorer, buffers & tabs
  map("n", "<leader>e", action("workbench.view.explorer"), { desc = "Explorer" })
  map("n", "<leader>be", action("workbench.action.showAllEditors"), { desc = "Buffer explorer" })
  map("n", "<leader><space>", action("workbench.action.showAllEditors"), { desc = "Pick buffer" })
  map("n", "<leader>bd", action("workbench.action.closeActiveEditor"), { desc = "Delete buffer" })
  map("n", "<leader>bo", action("workbench.action.closeOtherEditors"), { desc = "Delete other buffers" })
  map("n", "<leader>bc", action("workbench.action.showAllEditors"), { desc = "Pick buffer to close" })
  map("n", "<leader>bh", action("workbench.action.closeEditorsToTheLeft"), { desc = "Close buffers left" })
  map("n", "<leader>bl", action("workbench.action.closeEditorsToTheRight"), { desc = "Close buffers right" })
  map("n", "<leader>bp", toggle_pin, { desc = "Toggle pin" })
  map("n", "<leader>bP", action("workbench.action.closeUnpinnedEditors"), { desc = "Close unpinned" })
  map("n", "<leader>m", toggle_pin, { desc = "Toggle pin" })
  map("n", "<leader>M", action("workbench.action.showAllEditors"), { desc = "Pinned / open editors" })
  for i = 1, 5 do
    map("n", "<leader>" .. i, action("workbench.action.openEditorAtIndex" .. i), { desc = "Editor " .. i })
  end

  -- Pickers & search
  map("n", "<leader>/", action("workbench.action.findInFiles"), { desc = "Live grep" })
  map("n", "<leader>fg", action("workbench.action.findInFiles"), { desc = "Live grep" })
  map("n", "<leader>ff", action("workbench.action.quickOpen"), { desc = "Find files" })
  map("n", "<leader>fw", function()
    vscode.action(
      "workbench.action.findInFiles",
      { args = { { query = vim.fn.expand("<cword>"), triggerSearch = true } } }
    )
  end, { desc = "Grep word" })
  map("x", "<leader>fw", action("workbench.action.findInFiles"), { desc = "Grep selection" })
  map("n", "<leader>fb", action("workbench.action.showAllEditors"), { desc = "Buffers" })
  map("n", "<leader>fr", action("workbench.action.openRecent"), { desc = "Recent files" })
  map("n", "<leader>fG", action("workbench.view.scm"), { desc = "Git status" })
  map("n", "<leader>fs", action("workbench.action.showAllSymbols"), { desc = "Workspace symbols" })
  map("n", "<leader>fS", action("workbench.action.gotoSymbol"), { desc = "Document symbols" })
  map("n", "<leader>fd", action("workbench.actions.view.problems"), { desc = "Workspace diagnostics" })
  map("n", "<leader>fD", action("workbench.actions.view.problems"), { desc = "Buffer diagnostics" })
  map(
    "n",
    "<leader>ft",
    action("workbench.action.findInFiles", {
      args = {
        { query = "(TODO|FIXME|HACK|WARN|PERF|NOTE):", isRegex = true, isCaseSensitive = true, triggerSearch = true },
      },
    }),
    { desc = "TODO comments" }
  )
  map("n", "<leader>f/", action("actions.find"), { desc = "Find in buffer" })
  map("n", "<leader>fh", action("workbench.action.showCommands"), { desc = "Command palette" })
  map("n", "<leader>fk", action("workbench.action.openGlobalKeybindingsFile"), { desc = "Keybindings JSON" })
  map("n", "<leader>fc", action("workbench.action.openSettingsJson"), { desc = "Settings JSON" })
  map("n", "<leader>fN", action("notifications.showList"), { desc = "Notifications" })
  map({ "n", "x" }, "<leader>rr", action("workbench.action.replaceInFiles"), { desc = "Search and replace" })
  map("n", "<leader>rw", function()
    vscode.action("workbench.action.replaceInFiles", { args = { { query = vim.fn.expand("<cword>") } } })
  end, { desc = "Replace word" })

  -- Multi-key `g*` / `[*` / `]*` bindings stay in Neovim so VS Code never swallows `g`, `[`, or `]`
  -- as chord prefixes (preserving `gg`, `gs*`, `gS`, `[f`/`]f`, `[c`/`]c`, `[a`/`]a`).
  map("n", "gd", action("editor.action.revealDefinition"), { desc = "Definition" })
  map("n", "gD", action("editor.action.revealDefinitionAside"), { desc = "Definition in vsplit" })
  map("n", "gr", action("editor.action.referenceSearch.trigger"), { desc = "References" })
  map("n", "gI", action("editor.action.goToImplementation"), { desc = "Implementations" })
  map("n", "gy", action("editor.action.goToTypeDefinition"), { desc = "Type definition" })
  map("n", "gK", action("editor.action.triggerParameterHints"), { desc = "Signature help" })

  map("n", "[b", action("workbench.action.previousEditor"), { desc = "Prev buffer" })
  map("n", "]b", action("workbench.action.nextEditor"), { desc = "Next buffer" })
  map("n", "[d", action("editor.action.marker.prev"), { desc = "Prev diagnostic" })
  map("n", "]d", action("editor.action.marker.next"), { desc = "Next diagnostic" })
  map("n", "[h", action("workbench.action.editor.previousChange"), { desc = "Prev hunk" })
  map("n", "]h", action("workbench.action.editor.nextChange"), { desc = "Next hunk" })
  map("n", "[T", action("testing.goToPreviousMessage"), { desc = "Prev failed test" })
  map("n", "]T", action("testing.goToNextMessage"), { desc = "Next failed test" })

  -- LSP, code & diagnostics
  map({ "n", "x" }, "<leader>ca", action("editor.action.quickFix"), { desc = "Code action" })
  map("n", "<leader>cr", action("editor.action.rename"), { desc = "Rename symbol" })
  map("n", "<leader>cR", function()
    vscode.call("workbench.files.action.showActiveFileInExplorer")
    vscode.action("renameFile")
  end, { desc = "Rename file" })
  map("n", "<leader>cf", action("editor.action.formatDocument"), { desc = "Format document" })
  map("x", "<leader>cf", action("editor.action.formatSelection"), { desc = "Format selection" })
  map("n", "<leader>co", action("editor.action.organizeImports"), { desc = "Organize imports" })
  map("n", "<leader>cc", action("codelens.showLensesInCurrentLine"), { desc = "Run codelens" })
  map("n", "<leader>cd", action("editor.action.showHover"), { desc = "Line diagnostics / hover" })
  map("n", "<leader>cl", action("workbench.panel.output.focus"), { desc = "LSP / Output logs" })
  map("n", "<leader>o", action("outline.focus"), { desc = "Outline" })
  map("n", "<leader>xx", action("workbench.actions.view.problems"), { desc = "Workspace diagnostics" })
  map("n", "<leader>xX", action("workbench.actions.view.problems"), { desc = "Buffer diagnostics" })

  -- Git (Lazygit runs in the external terminal)
  map("n", "<leader>gc", action("git.checkout"), { desc = "Switch git branch" })
  map("n", "<leader>gd", action("git.viewChanges"), { desc = "Diff open" })
  map("n", "<leader>gD", action("workbench.action.closeActiveEditor"), { desc = "Diff close" })
  map("n", "<leader>gh", action("timeline.focus"), { desc = "File history" })
  map({ "n", "x" }, "<leader>gs", action("git.stageSelectedRanges"), { desc = "Stage hunk" })
  map({ "n", "x" }, "<leader>gr", action("git.revertSelectedRanges"), { desc = "Reset hunk" })
  map("n", "<leader>gS", action("git.stage"), { desc = "Stage buffer" })
  map("n", "<leader>gR", action("git.clean"), { desc = "Reset buffer" })
  map("n", "<leader>gu", action("git.unstageSelectedRanges"), { desc = "Undo stage hunk" })
  map("n", "<leader>gp", action("editor.action.dirtydiff.next"), { desc = "Preview hunk inline" })
  map("n", "<leader>gb", action("git.blame.toggleEditorDecoration"), { desc = "Toggle inline blame" })

  -- Tests & sessions
  map("n", "<leader>tt", action("testing.runAtCursor"), { desc = "Run nearest test" })
  map("n", "<leader>tT", action("testing.runCurrentFile"), { desc = "Run current file" })
  map("n", "<leader>ta", action("testing.runAll"), { desc = "Run all tests" })
  map("n", "<leader>tl", action("testing.reRunLastRun"), { desc = "Re-run last test" })
  map("n", "<leader>tS", action("testing.cancelRun"), { desc = "Stop test" })
  map("n", "<leader>ts", action("workbench.view.testing.focus"), { desc = "Test summary" })
  map("n", "<leader>to", action("testing.openMessageInEditor"), { desc = "Test output" })
  map("n", "<leader>tO", action("testing.openOutputPeek"), { desc = "Test output peek" })
  map("n", "<leader>SS", action("workbench.action.openRecent"), { desc = "Select session / project" })

  -- UI toggles
  map("n", "<leader>ud", action("errorLens.toggle"), { desc = "Toggle inline diagnostics" })
  map("n", "<leader>uv", action("errorLens.toggle"), { desc = "Toggle inline diagnostics" })
  map(
    "n",
    "<leader>uh",
    action("workbench.action.openSettings", { args = { "@id:editor.inlayHints.enabled" } }),
    { desc = "Inlay hints setting" }
  )
  map("n", "<leader>ub", action("git.blame.toggleEditorDecoration"), { desc = "Toggle inline git blame" })
  map("n", "<leader>ut", action("editor.action.toggleStickyScroll"), { desc = "Toggle sticky scroll" })
  map("n", "<leader>um", action("markdown.showPreviewToSide"), { desc = "Markdown preview" })
  map("n", "<leader>uw", action("editor.action.toggleWordWrap"), { desc = "Toggle word wrap" })
  map("n", "<leader>ul", toggle_relative_numbers, { desc = "Toggle relative line numbers" })
  map("n", "<leader>uz", action("workbench.action.toggleZenMode"), { desc = "Toggle Zen mode" })
  map("n", "<leader>un", action("notifications.clearAll"), { desc = "Dismiss notifications" })

  local group = vim.api.nvim_create_augroup("user_vscode", { clear = true })

  vim.api.nvim_create_autocmd("TextYankPost", {
    group = group,
    callback = function()
      vim.hl.on_yank({ timeout = 150 })
    end,
  })

  vim.api.nvim_create_autocmd("InsertEnter", {
    group = group,
    callback = function()
      set_line_numbers(false)
    end,
  })

  vim.api.nvim_create_autocmd({ "InsertLeave", "BufEnter", "WinEnter" }, {
    group = group,
    callback = function()
      if vim.fn.mode() ~= "i" then
        set_line_numbers(vim.g.relativenumber ~= false)
      end
    end,
  })
end
