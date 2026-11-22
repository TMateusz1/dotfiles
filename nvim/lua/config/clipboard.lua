-- Deferred so the provider lookup doesn't slow startup.
vim.schedule(function()
  if vim.fn.has("mac") == 0 then
    -- VM over SSH/Zellij: copy and paste via OSC 52. Requires Kitty
    -- (`read-clipboard`) and Zellij (`dangerously_enable_paste_buffer_read`).
    local osc52 = require("vim.ui.clipboard.osc52")
    vim.g.clipboard = {
      name = "OSC 52",
      copy = { ["+"] = osc52.copy("+"), ["*"] = osc52.copy("*") },
      paste = { ["+"] = osc52.paste("+"), ["*"] = osc52.paste("*") },
    }
  end
  vim.opt.clipboard = "unnamedplus"
end)
