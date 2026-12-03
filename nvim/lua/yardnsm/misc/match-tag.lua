-- Highlight the tag pair that encloses the cursor (HTML, XML, JSX), using treesitter.
--
-- A tiny replacement for MatchTagAlways: when the cursor is on a tag or anywhere inside an element,
-- the names of its opening and closing tags are highlighted with the `MatchTag` group.

local M = {}

local ns = vim.api.nvim_create_namespace("yardnsm.match_tag")

-- Element nodes, and the children of theirs that are the tags to highlight
local ELEMENTS = {
  element = true, -- html, xml
  script_element = true, -- html
  style_element = true, -- html
  jsx_element = true, -- jsx, tsx
}

local TAGS = {
  start_tag = true, -- html
  end_tag = true,
  self_closing_tag = true,
  STag = true, -- xml
  ETag = true,
  EmptyElemTag = true,
  jsx_opening_element = true, -- jsx, tsx
  jsx_closing_element = true,
}

-- Nodes that are both the element and its (only) tag
local SELF_CLOSING = {
  jsx_self_closing_element = true,
}

-- The name inside a tag (`div` in `<div class="a">`)
local TAG_NAMES = {
  tag_name = true, -- html
  Name = true, -- xml
}

-- Only highlight the tag's name, not its attributes. Tags without a name (JSX fragments: `<>`) are
-- highlighted as a whole.
---@param tag TSNode
---@return TSNode
local get_tag_name = function(tag)
  local name = tag:field("name")[1] -- jsx, tsx
  if name then
    return name
  end

  for child in tag:iter_children() do
    if TAG_NAMES[child:type()] then
      return child
    end
  end

  return tag
end

M.config = {
  filetypes = { "html", "xhtml", "xml", "javascriptreact", "typescriptreact" },
  hl_group = "MatchTag",
  -- Above treesitter (100) and semantic tokens
  priority = 150,
}

---@param node TSNode?
---@return TSNode[]
local get_enclosing_tags = function(node)
  while node do
    local type = node:type()

    if SELF_CLOSING[type] then
      return { node }
    end

    if ELEMENTS[type] then
      local tags = {}
      for child in node:iter_children() do
        if TAGS[child:type()] then
          table.insert(tags, child)
        end
      end

      if #tags > 0 then
        return tags
      end
    end

    node = node:parent()
  end

  return {}
end

local clear = function(bufnr)
  vim.api.nvim_buf_clear_namespace(bufnr, ns, 0, -1)
end

local update = function(bufnr)
  clear(bufnr)

  local ok, parser = pcall(vim.treesitter.get_parser, bufnr)
  if not ok or not parser then
    return
  end

  -- Make sure the tree reflects the latest edits (this is incremental, so it's cheap)
  parser:parse()

  local cursor = vim.api.nvim_win_get_cursor(0)
  local node = vim.treesitter.get_node({
    bufnr = bufnr,
    pos = { cursor[1] - 1, cursor[2] },
    ignore_injections = false,
  })

  for _, tag in ipairs(get_enclosing_tags(node)) do
    local start_row, start_col, end_row, end_col = get_tag_name(tag):range()

    vim.api.nvim_buf_set_extmark(bufnr, ns, start_row, start_col, {
      end_row = end_row,
      end_col = end_col,
      hl_group = M.config.hl_group,
      priority = M.config.priority,
    })
  end
end

---@param opts? { filetypes?: string[], hl_group?: string, priority?: integer }
M.setup = function(opts)
  M.config = vim.tbl_deep_extend("force", M.config, opts or {})

  local augroup = vim.api.nvim_create_augroup("yardnsm.match_tag", { clear = true })

  vim.api.nvim_create_autocmd("FileType", {
    group = augroup,
    pattern = M.config.filetypes,
    callback = function(ev)
      local bufnr = ev.buf

      -- Don't add the buffer autocmds twice (e.g. when the filetype is set again)
      vim.api.nvim_clear_autocmds({ group = augroup, buffer = bufnr })

      vim.api.nvim_create_autocmd({ "CursorMoved", "CursorMovedI", "BufEnter" }, {
        group = augroup,
        buffer = bufnr,
        callback = function()
          update(bufnr)
        end,
      })

      vim.api.nvim_create_autocmd({ "BufLeave", "WinLeave" }, {
        group = augroup,
        buffer = bufnr,
        callback = function()
          clear(bufnr)
        end,
      })

      update(bufnr)
    end,
  })
end

return M
