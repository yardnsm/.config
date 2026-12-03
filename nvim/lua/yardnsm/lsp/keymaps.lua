local M = {}

M.setup = function()
  -- Disable the default mappings (:h lsp-defaults-disable)
  vim.api.nvim_create_autocmd("LspAttach", {
    callback = function (ev)
      -- vim.keymap.del("n", "grn", { buffer = ev.buf })
      -- vim.keymap.del("n", "gra", { buffer = ev.buf })
      -- vim.keymap.del("n", "grr", { buffer = ev.buf })
      -- vim.keymap.del("n", "gri", { buffer = ev.buf })
      -- vim.keymap.del("n", "grt", { buffer = ev.buf })
      -- vim.keymap.del("i", "<C-s>", { buffer = ev.buf })
    end
  })
end

M.setup_buffer = function(bufnr)
  local map = function(mode, lhs, rhs, desc)
    vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, silent = true, desc = desc })
  end

  -- Jumps
  map("n", "gd", function() Snacks.picker.lsp_definitions() end, "LSP Definitions")
  map("n", "gy", function() Snacks.picker.lsp_type_definitions() end, "LSP Type Definitions")
  map("n", "gi", function() Snacks.picker.lsp_implementations() end, "LSP Implementations")
  map("n", "gr", function() Snacks.picker.lsp_references() end, "LSP References")
  map("n", "gD", vim.lsp.buf.declaration, "LSP Declaration")

  -- Docs (the border comes from 'winborder', see ../options.lua)
  map("n", "K", vim.lsp.buf.hover, "Hover")
  map("i", "<C-k>", vim.lsp.buf.signature_help, "Signature Help")

  -- Actions
  -- <leader>l for [l]anguage
  map("n", "<leader>lr", vim.lsp.buf.rename, "Rename")
  map("n", "<leader>lf", "<cmd>Format<CR>", "Format")
  map("n", "<leader>la", vim.lsp.buf.code_action, "Code Action")

  -- Diagnostics
  map("n", "[g", function() vim.diagnostic.jump({ count = -1, float = true }) end, "Previous Diagnostic")
  map("n", "]g", function() vim.diagnostic.jump({ count = 1, float = true }) end, "Next Diagnostic")
  map("n", "gl", vim.diagnostic.open_float, "Line Diagnostics")
  map("n", "<leader>lg", vim.diagnostic.setloclist, "Diagnostics to Location List")
end

return M
