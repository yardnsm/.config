-- User commands

local command = vim.api.nvim_create_user_command

-- Strip traling spaces
-- Taken from http://vim.wikia.com/wiki/Remove_unwanted_spaces
command("StripTrailingWhitespace", function()
  if vim.bo.binary or vim.bo.filetype == "diff" then
    return
  end

  local view = vim.fn.winsaveview()
  vim.cmd([[keeppatterns %s/\s\+$//e]])
  vim.fn.winrestview(view)
end, { bar = true, desc = "Strip trailing whitespace" })

-- Delete a buffer without closing the window
command("BQ", "bp | sp | bn | bd", { desc = "Delete the buffer, keep the window" })

-- Search in all currently opened buffers
-- Taken from http://vim.wikia.com/wiki/Search_on_all_opened_buffers
command("GrepAll", function(opts)
  vim.fn.setqflist({})
  vim.cmd("bufdo vimgrepadd " .. opts.args .. " %")
  vim.cmd("cnext")
  vim.cmd("copen")
end, { nargs = 1, desc = "Search in all open buffers" })
