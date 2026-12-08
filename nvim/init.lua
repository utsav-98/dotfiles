-- bootstrap lazy.nvim, LazyVim and your plugins
require("config.lazy")
vim.opt.clipboard = "unnamedplus"
vim.cmd("colorscheme gruvbox-material")
vim.keymap.set("n", "<C-p>", function()
  vim.cmd("Dired")
end)
