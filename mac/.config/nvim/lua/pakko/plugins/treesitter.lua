-- lua/pakko/plugins/treesitter.lua
return {
  "nvim-treesitter/nvim-treesitter",
  lazy = false, -- force load at startup while debugging
  build = ":TSUpdate",
  main = "nvim-treesitter.configs", -- this is the module lazy will require
  dependencies = {
    "windwp/nvim-ts-autotag",
  },
  opts = {
    highlight = { enable = true },
    indent = { enable = true },
    autotag = { enable = true },
    rainbow = { enable = true, extended_mode = true },
    incremental_selection = {
      enable = true,
      keymaps = {
        init_selection = "<C-space>",
        node_incremental = "<C-space>",
        scope_incremental = false,
        node_decremental = "<bs>",
      },
    },
  },
}
