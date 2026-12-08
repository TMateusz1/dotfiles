vim.g.mapleader = " "
vim.g.maplocalleader = " "

local opt = vim.opt

opt.ignorecase = true
opt.smartcase = true
opt.hlsearch = true
opt.incsearch = true
opt.clipboard = "unnamedplus"

vim.keymap.set("n", "<Esc>", "<cmd>nohlsearch<CR>")

if vim.g.vscode then
  require("config.vscode")
else
  require("config.standalone")
end
