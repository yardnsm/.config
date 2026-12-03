-- Keymaps
--
-- Loaded after the plugins, so these win over anything they map.

local map = vim.keymap.set

-- Movement

-- Move vertically by visual line
map("n", "j", "gj")
map("n", "k", "gk")
map("n", "^", "g^")
map("n", "$", "g$")

-- Scroll the viewport faster
map("n", "<C-e>", "3<C-e>")
map("n", "<C-y>", "3<C-y>")

-- Use `t` for tabs, as I'm not using tags (...yet); this overrides the built-in tag mappings
map("n", "]t", "<cmd>tabnext<CR>", { desc = "Next tab" })
map("n", "[t", "<cmd>tabprevious<CR>", { desc = "Previous tab" })

-- https://github.com/mhinz/vim-galore#saner-behavior-of-n-and-n
map({ "n", "x", "o" }, "n", "'Nn'[v:searchforward]", { expr = true })
map({ "n", "x", "o" }, "N", "'nN'[v:searchforward]", { expr = true })

-- Editing

-- Keep blocks selected after indenting
map("x", ">", ">gv")
map("x", "<", "<gv")

-- Convert the current word to uppercase when in INSERT mode
map("i", "<C-u>", "<ESC>gUiwgi")

-- Format instead of Ex-mode
map("n", "Q", "gq")

-- Make `S` works like `X` is to `x`
map("n", "S", "ch")

-- Make <S-Tab> inverse <Tab> (:h i_CTRL-D)
map("i", "<S-Tab>", "<C-d>")

-- Paste over selection without updating the yank register
map("x", "p", '"_dP')
map("x", "_p", "p")

-- Move lines
map("n", "<A-j>", "<cmd>m .+1<cr>==")
map("n", "<A-k>", "<cmd>m .-2<cr>==")
map("i", "<A-j>", "<esc><cmd>m .+1<cr>==gi")
map("i", "<A-k>", "<esc><cmd>m .-2<cr>==gi")
map("x", "<A-j>", ":m '>+1<cr>gv=gv")
map("x", "<A-k>", ":m '<-2<cr>gv=gv")

-- Add undo break
map("i", ",", ",<C-g>u")
map("i", ".", ".<C-g>u")
map("i", ";", ";<C-g>u")

-- Add a comment above / below
map("n", "gco", "o<esc>Vcx<esc><cmd>normal gcc<cr>fxa<bs>")
map("n", "gcO", "O<esc>Vcx<esc><cmd>normal gcc<cr>fxa<bs>")

-- Clipboard

-- Copy to clipboard
map("x", "<C-c>", '"+y')
map({ "n", "x" }, "<leader>y", '"+y', { desc = "Yank to clipboard" })

-- +y to copy to clipboard
map({ "n", "x" }, "+", '"+')

-- Search and replace

-- Search and replace the word under the cursor (with confirmation prompt)
map("n", "<leader>sw", [[:%s/\<<C-r><C-w>\>//c<Left><Left>]], { desc = "Replace word under cursor" })
map("n", "<leader>ss", [[:%s/<C-r><C-w>//c<Left><Left>]], { desc = "Replace text under cursor" })

-- Substitute the last search
map("n", "gs", ":%s~~")
map("x", "gs", ":s~~")

-- Toggle search highlight
-- TODO https://github.com/LazyVim/LazyVim/blob/12818a6cb499456f4903c5d8e68af43753ebc869/lua/lazyvim/config/keymaps.lua#L43-L44
map("n", "<ESC>", "<cmd>set hlsearch!<CR>")

-- Enable hlsearch before searching
map("n", "/", "<cmd>set hlsearch<CR>/")
map("n", "?", "<cmd>set hlsearch<CR>?")

-- Count matches
map("n", "<leader>C", "<cmd>%s///gn<CR>", { desc = "Count matches of the last search" })

-- Folds

-- Space opens/closes folds
map("n", "<CR>", "za")

-- Fold Levels
map("n", "z2", "zMzr")
map("n", "z3", "zMzrzr")

-- Toggles
-- <leader>t for [t]oggle

map("n", "<leader>tm", function()
  vim.o.mouse = vim.o.mouse == "a" and "" or "a"
end, { desc = "Toggle mouse" })

map("n", "<leader>tn", "<cmd>set relativenumber!<CR>", { desc = "Toggle relative numbers" })
map("n", "<leader>tp", "<cmd>set paste!<CR>", { desc = "Toggle paste" })
map("n", "<leader>tf", "<cmd>set foldenable!<CR>", { desc = "Toggle folds" })
map("n", "<leader>tc", "<cmd>set cursorline!<CR>", { desc = "Toggle cursorline" })
map("n", "<leader>tw", "<cmd>set wrap!<CR>", { desc = "Toggle wrap" })

-- Misc

-- Quick access to init.lua
map("n", "<leader>ev", "<cmd>vsplit $MYVIMRC<CR>zm", { desc = "Edit init.lua" })

-- Close all
map("n", "<leader><BS>", "<cmd>qa<CR>", { desc = "Quit all" })

-- Abbreviations

map("ca", "Q", "q")
map("ca", "Qa", "qa")
map("ca", "QA", "qa")
map("ca", "Wq", "wq")
map("ca", "WQ", "wq")
map("ca", "qQ", "q!")
map("ca", "bq", "BQ")
map("ca", "bd", "BQ")

-- Insert a Shebang
-- https://github.com/junegunn/dotfiles/blob/master/vimrc#L567
map("ia", "#!!", function()
  local ft = vim.bo.filetype
  return "#!/usr/bin/env" .. (ft == "" and "" or " " .. ft)
end, { expr = true })

-- Window navigation

-- Move between windows, and to the next tmux pane when there's no window in that direction
-- https://medium.com/@musickcorym/fixing-the-lag-why-i-ditched-vim-tmux-navigator-for-a-faster-plugin-free-setup-239da138e4aa
local function smart_move(direction, tmux_cmd)
  local curwin = vim.api.nvim_get_current_win()
  vim.cmd("wincmd " .. direction)
  if curwin == vim.api.nvim_get_current_win() then
    vim.fn.system("tmux select-pane " .. tmux_cmd)
  end
end

map("n", "<C-h>", function() smart_move("h", "-L") end, { silent = true })
map("n", "<C-j>", function() smart_move("j", "-D") end, { silent = true })
map("n", "<C-k>", function() smart_move("k", "-U") end, { silent = true })
map("n", "<C-l>", function() smart_move("l", "-R") end, { silent = true })
