-- Filetypes that Neovim doesn't detect (or detects differently) on its own
-- See `:h vim.filetype.add()`

vim.filetype.add({
  extension = {
    ejs = "html",
    svg = "xml",
    ["zsh-before"] = "zsh",
  },
})
