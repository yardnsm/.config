local M = {}

M.setup = function()
  -- NOTE: hover/signatureHelp borders are now set at the call site via
  -- `vim.lsp.buf.hover({ border = ... })` in lsp/keymaps.lua (the old
  -- `vim.lsp.with(vim.lsp.handlers...)` pattern was deprecated in nvim 0.11).

  -- Change semantic tokens priority to not override treesitter
  vim.hl.priorities.semantic_tokens = 95
end

return M
