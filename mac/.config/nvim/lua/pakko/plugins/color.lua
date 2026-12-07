return {
  {
    "EdenEast/nightfox.nvim",
    lazy = true,
    opts = {
      options = {
        transparent = true,
      },
    },
  },
  {
    "rose-pine/neovim",
    name = "rose-pine",
    lazy = true,
    config = function()
      vim.cmd("colorscheme rose-pine")
    end,
  },
  {
    "catppuccin/nvim",
    lazy = true,
    name = "catppuccin",
    config = function()
      require("catppuccin").setup({
        flavour = "macchiato",
        default_integrations = true,
        transparent_background = true,
      })
      vim.cmd("colorscheme catppuccin")
    end,
    integrations = {
      cmp = true,
      treesitter = true,
      gitsigns = true,
      bufferline = false,
      snacks = {
        enabled = true,
        indent_scope_color = "",
      },
    },
    priority = 1000,
  },
  {
    "savq/melange-nvim",
    lazy = true,
  },
  -- Using Lazy
  {
    "navarasu/onedark.nvim",
    lazy = true,
    priority = 1000, -- make sure to load this before all the other start plugins
    config = function()
      require("onedark").setup({
        style = "darker",
      })
      require("onedark").load()
    end,
  },
  {
    "LazyVim/LazyVim",
    opts = {
      colorscheme = "onedark",
    },
  },
}
