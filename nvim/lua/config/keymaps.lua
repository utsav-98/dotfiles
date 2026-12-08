-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

local keymap = vim.keymap.set
local Terminal = require("toggleterm.terminal").Terminal

vim.api.nvim_create_autocmd("FileType", {
  pattern = { "c", "cpp" },
  callback = function()
    keymap("n", "<leader>cp", function()
      vim.cmd("w") -- save file

      local filename = vim.fn.expand("%") -- full path
      local output = vim.fn.expand("%:t:r") -- filename without extension
      local filetype = vim.bo.filetype -- "c" or "cpp"

      local compiler
      if filetype == "c" then
        compiler = "gcc"
      else
        compiler = "g++"
      end

      local compile_cmd = compiler .. " " .. filename .. " -Wall -O2 -o " .. output .. " && ./" .. output

      local term = Terminal:new({
        cmd = compile_cmd,
        direction = "float",
        close_on_exit = false,
        hidden = true,
        float_opts = {
          border = "rounded",
          width = 100,
          height = 30,
          winblend = 3,
        },
      })

      term:toggle()
    end, { desc = "Compile & Run C/C++", buffer = true })
  end,
})

-- Format code with LSP / null-ls
-- Place this inside your on_attach function for LSP, so it only works in buffers with an LSP attached
vim.keymap.set("n", "<leader>fa", function()
  vim.lsp.buf.format({ async = true })
end, { noremap = true, silent = true, desc = "Format code" })

--vim.keymap.set('n', '<c-h>', ':wincmd h<CR>')
--vim.keymap.set('n', '<c-j>', ':wincmd j<CR>')
--vim.keymap.set('n', '<c-l>', ':wincmd l<CR>')
--vim.keymap.set('n', '<c-k>', ':wincmd k<CR>')
