return {
  {
    "williamboman/mason.nvim",
    config = function()
      require("mason").setup()
    end,
  },
  {
    "williamboman/mason-lspconfig.nvim",
    config = function()
      require("mason-lspconfig").setup({
        ensure_installed = {
          "lua_ls",
          "rust_analyzer",
          "clangd",
          "eslint",
          "pyre",
          "djlint",
          "htmx",
        },
      })
    end,
  },
  {
    "neovim/nvim-lspconfig",
    config = function()
      local lspconfig = require("lspconfig")

      lspconfig.lua_ls.setup({})
      lspconfig.rust_analyzer.setup({})
      lspconfig.clangd.setup({})
      lspconfig.eslint.setup({})
      lspconfig.pyre.setup({})
      lspconfig.djlint.setup({})
      lspconfig.htmx.setup({})
      local nmap = function(keys, func, desc)
        vim.keymap.set("n", keys, func, { buffer = bufnr, desc = "LSP: " .. (desc or "") })
      end

      vim.bo[bufnr].omnifunc = "v:lua.vim.lsp.omnifunc"

      vim.keymap.set("i", "<C-k>", vim.lsp.buf.signature_help, { buffer = 0 })
      nmap("K", vim.lsp.buf.hover, "Hover documentation")
      nmap("<leader>ca", vim.lsp.buf.code_action, "Code Action")
      nmap("gd", vim.lsp.buf.definition, "Goto definition")
      nmap("gD", vim.lsp.buf.declaration, "Goto declaration")
      nmap("gI", vim.lsp.buf.implementation, "Goto implementation")
      nmap("<leader>Ic", vim.lsp.buf.incoming_calls, "Incoming Calls")
      nmap("<leader>Oc", vim.lsp.buf.outgoing_calls, "Outgoing Calls")
      nmap("gr", require("telescope.builtin").lsp_references, "Goto references")
      nmap("<leader>rn", vim.lsp.buf.rename, "Rename symbol")
      nmap("<leader>D", vim.lsp.buf.type_definition, "Type Definition")
      nmap("<leader>ds", require("telescope.builtin").lsp_document_symbols, "Document symbols")
      nmap("<leader>ws", require("telescope.builtin").lsp_dynamic_workspace_symbols, "Workspace symbols")
    end,
  },
}
