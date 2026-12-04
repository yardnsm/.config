local mason_tsc = vim.fs.joinpath(vim.fn.stdpath("data"), "mason", "bin", "tsc")

---@type vim.lsp.Config
return vim.tbl_deep_extend("force", vim.deepcopy(vim.lsp.config.tsgo or {}), {
  cmd = { vim.fn.executable(mason_tsc) == 1 and mason_tsc or "tsc", "--lsp", "--stdio" },
})
