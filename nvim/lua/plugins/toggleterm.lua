return {
  "akinsho/toggleterm.nvim",
  version = "*",
  config = function()
    require("toggleterm").setup({
      size = 15,
      open_mapping = [[<c-\>]], -- optional: Ctrl+\ to open terminal manually
      direction = "float", -- floating terminal
      shade_terminals = true,
      start_in_insert = true,
      insert_mappings = true,
      persist_size = true,
      close_on_exit = false,
      shell = vim.o.shell,
      float_opts = {
        border = "rounded",
        width = 100,
        height = 30,
        winblend = 3,
      },
    })
  end,
}
