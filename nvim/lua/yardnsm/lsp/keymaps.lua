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
  local opts = { noremap = true, silent = true }

  -- Jumps
  vim.keymap.set("n", "gd", function() Snacks.picker.lsp_definitions() end, { buffer = bufnr, desc = "LSP Definitions" })
  vim.keymap.set("n", "gy", function() Snacks.picker.lsp_type_definitions() end, { buffer = bufnr, desc = "LSP Type Definitions" })
  vim.keymap.set("n", "gi", function() Snacks.picker.lsp_implementations() end, { buffer = bufnr, desc = "LSP Implementations" })
  vim.keymap.set("n", "gr", function() Snacks.picker.lsp_references() end, { buffer = bufnr, desc = "LSP References" })
  vim.api.nvim_buf_set_keymap(bufnr, "n", "gD", "<cmd>lua vim.lsp.buf.declaration()<CR>", opts)

  -- Docs
  vim.api.nvim_buf_set_keymap(bufnr, "n", "K", "<cmd>lua vim.lsp.buf.hover({ border = 'rounded' })<CR>", opts)
  vim.api.nvim_buf_set_keymap(bufnr, "i", "<C-k>", "<cmd>lua vim.lsp.buf.signature_help({ border = 'rounded' })<CR>", opts)

  -- Actions
  -- <leader>l for [l]anguage
  vim.api.nvim_buf_set_keymap(bufnr, "n", "<leader>lr", "<cmd>lua vim.lsp.buf.rename()<CR>", opts)
  vim.api.nvim_buf_set_keymap(bufnr, "n", "<leader>lf", "<cmd>Format<CR>", opts)
  vim.keymap.set("n", "<leader>la", function() vim.lsp.buf.code_action() end, { buffer = bufnr, desc = "Code Action" })

  -- Diagnostics
  vim.api.nvim_buf_set_keymap(bufnr, "n", "[g", "<cmd>lua vim.diagnostic.goto_prev({ float = true })<CR>", opts)
  vim.api.nvim_buf_set_keymap(bufnr, "n", "]g", "<cmd>lua vim.diagnostic.goto_next({ float = true })<CR>", opts)
  vim.api.nvim_buf_set_keymap(bufnr, "n", "gl", "<cmd>lua vim.diagnostic.open_float()<CR>", opts)
  vim.api.nvim_buf_set_keymap(bufnr, "n", "<leader>lg", "<cmd>lua vim.diagnostic.setloclist()<CR>", opts)
end

return M
