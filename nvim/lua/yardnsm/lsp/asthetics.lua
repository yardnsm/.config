local M = {}

M.setup = function()
  -- NOTE: hover/signatureHelp borders come from the global 'winborder' option (see ../options.lua).

  -- Change semantic tokens priority to not override treesitter
  vim.hl.priorities.semantic_tokens = 95
end

return M
