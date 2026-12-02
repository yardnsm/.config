-- vim: set foldmethod=marker foldlevel=0:

-- -------------------------------------------------------------------------------
--      _       _ __    __
--     (_)___  (_) /_  / /_  ______ _
--    / / __ \/ / __/ / / / / / __ `/
--   / / / / / / /__ / / /_/ / /_/ /
--  /_/_/ /_/_/\__(_)_/\__,_/\__,_/
--                     yardnsm's init.lua
-- -------------------------------------------------------------------------------

-- This init.lua file is intended to be used with the latest version of neovim. Options, mappings,
-- commands and abbreviations live here; plugins and everything else under ./lua/yardnsm.

local opt = vim.opt
local map = vim.keymap.set

-- General {{{

opt.fileencoding = "utf-8"
opt.modelines = 1                     -- enable modelines

vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- }}}
-- Lua Integration {{{

require("yardnsm")

-- }}}
-- Editor {{{

opt.mouse = "nv"
opt.mousemodel = "popup"

opt.number = true                     -- show line numbers
opt.relativenumber = true             -- set relative numbers
opt.linebreak = true                  -- wraps between words
opt.textwidth = 100                   -- cuz percision matter
opt.list = true                       -- show invisibles
opt.scrolloff = 8                     -- allows to scroll of the screen
opt.hidden = true                     -- allow switching buffers w/o saving
opt.backspace = "indent"              -- INSERT is for INSERT, not DELETE
opt.joinspaces = false                -- only insert a single space after '.', '!' and '?' with the join command

opt.wildmenu = true                   -- enable wildmenu for completion
opt.wildmode = "full"                 -- completion mode

opt.cursorline = true                 -- highlight current line (may cause vim to be slower)
opt.colorcolumn = "+0"                -- make the 'colorcolumn' same as 'textwidth'

opt.showcmd = true                    -- show command in normal (when typed)
opt.report = 0                        -- always display the count of lines yanked or deleted on the message line

-- Invisibles
-- See also ./lua/yardnsm/autocommands.lua for the listchars change based on expandtab
opt.showbreak = "↪"
opt.listchars = { tab = "» ", space = " ", eol = " ", trail = "·", nbsp = "_" } -- ¬

-- Change the split border, and make diff mode look better
opt.fillchars:append({ eob = " ", vert = "│", diff = "╱" }) -- ┃

-- Global status line
opt.laststatus = 3

-- }}}
-- Colors and Syntax {{{

opt.background = "dark"               -- assume a dark background
opt.termguicolors = true              -- use true colors in the treminal

-- Highlight conflict markerts
vim.cmd([[match Error '^\(<\|=\|>\)\{7\}\([^=].\+\)\?$']])

-- }}}
-- Folding {{{

opt.foldmethod = "indent"             -- base folds on indentation by default
opt.foldmarker = "{{{,}}}"            -- default fold marker
opt.foldlevelstart = 10               -- open most folds by default
opt.foldnestmax = 10                  -- max nested folds

-- }}}
-- Search {{{

opt.incsearch = true                  -- shows matches as you type
opt.smartcase = true                  -- if caps, watch case
opt.ignorecase = true                 -- ignore case if all lowercase
opt.hlsearch = true                   -- highlight search results
opt.gdefault = true                   -- make search and replace global for the line
opt.magic = true                      -- turn magic on for regular expressions
opt.inccommand = "split"              -- shows the effects of the substitute command incrementally, as you type

-- Use `rg` instead of `grep`, or `ag` if that's what we have
if vim.fn.executable("rg") == 1 then
  opt.grepprg = "rg --vimgrep --smart-case --hidden --exclude .git --no-heading"
elseif vim.fn.executable("ag") == 1 then
  opt.grepprg = "ag --vimgrep --smart-case --hidden --ignore .git"
end

-- }}}
-- Indent {{{

-- Default to 2 spaces indentation

opt.autoindent = true                 -- copy indent from current line when starting a new line
opt.smartindent = true
opt.smarttab = true
opt.expandtab = true                  -- use spaces
opt.shiftround = true                 -- round indent to multiplies of shiftwidth

opt.shiftwidth = 2                    -- for `>>`, `<<`, `==`
opt.softtabstop = 2                   -- number of spaces in <tab> when editing
opt.tabstop = 2                       -- number of *visual* spaces per <tab>

-- }}}
-- File system {{{

opt.autoread = true                   -- detect when a file is changed

opt.undofile = false                  -- disable undofiles
-- opt.backup = false                    -- disable backups
-- opt.swapfile = false                  -- disable swaps

-- }}}
-- Misc {{{

opt.lazyredraw = true                 -- don't redraw while performing macros
opt.winhighlight = "Normal:Normal"

opt.splitbelow = true                 -- split below by default
opt.splitright = true                 -- split right by default

opt.shortmess:append("cI")            -- do not show completion-menu messages + :intro message
opt.completeopt:remove("preview")     -- disable preview window

opt.updatetime = 300

-- }}}
-- Mappings {{{

-- Move vertically by visual line
map("n", "j", "gj")
map("n", "k", "gk")
map("n", "^", "g^")
map("n", "$", "g$")

-- Keep blocks selected after indenting
map("v", ">", ">gv")
map("v", "<", "<gv")

-- Search and replace the word under the cursor (with confirmation prompt)
map("n", "<leader>sw", [[:%s/\<<C-r><C-w>\>//c<Left><Left>]])
map("n", "<leader>ss", [[:%s/<C-r><C-w>//c<Left><Left>]])

-- Substitute the last search
map("n", "gs", ":%s~~", { remap = true })
map("v", "gs", ":s~~", { remap = true })

-- Toggle search highlight
-- TODO https://github.com/LazyVim/LazyVim/blob/12818a6cb499456f4903c5d8e68af43753ebc869/lua/lazyvim/config/keymaps.lua#L43-L44
map("n", "<ESC>", ":set hlsearch!<CR>")

-- Enable hlsearch before searching
map("n", "/", ":set hlsearch<CR>/")
map("n", "?", ":set hlsearch<CR>?")

-- Quick access to init.lua
map("n", "<leader>ev", ":vsplit $MYVIMRC<CR>zm")
map("n", "<leader>sv", ":source $MYVIMRC<CR>")

-- Space opens/closes folds
map("n", "<CR>", "za")

-- Fold Levels
map("n", "z2", "zMzr")
map("n", "z3", "zMzrzr")

-- Convert the current word to uppercase when in INSERT mode
map("i", "<C-u>", "<ESC>gUiwgi")

-- Toggles
-- <leader>t for [t]oggle
map("n", "<leader>tm", ":call functions#ToggleMouse()<CR>")
map("n", "<leader>tn", ":set relativenumber!<CR>")
map("n", "<leader>tp", ":set paste!<CR>")
map("n", "<leader>tf", ":set foldenable!<CR>")
map("n", "<leader>tc", ":set cursorline!<CR>")
map("n", "<leader>tw", ":set wrap!<CR>")

-- Copy to clipboard
map("v", "<C-c>", '"+y')
map("n", "<leader>y", '"+y')
map("v", "<leader>y", '"+y')

-- Format instead of Ex-mode
map("n", "Q", "gq", { remap = true })

-- +y to copy to clipboard
map("n", "+", '"+')
map("v", "+", '"+')

-- Make `S` works like `X` is to `x`
map("n", "S", "ch")

-- Scroll the viewport faster
map("n", "<C-e>", "3<C-e>")
map("n", "<C-y>", "3<C-y>")

-- Count matches
map("n", "<leader>C", ":%s///gn<CR>")

-- Make <S-Tab> inverse <Tab> (:h i_CTRL-D)
map("i", "<S-Tab>", "<C-d>")

-- Paste over selection without updating the yank register
map("v", "p", '"_dP')
map("v", "_p", "p")

-- Close all
map("n", "<leader><BS>", ":qa<CR>")

-- Move lines
map("n", "<A-j>", "<cmd>m .+1<cr>==")
map("n", "<A-k>", "<cmd>m .-2<cr>==")
map("i", "<A-j>", "<esc><cmd>m .+1<cr>==gi")
map("i", "<A-k>", "<esc><cmd>m .-2<cr>==gi")
map("v", "<A-j>", ":m '>+1<cr>gv=gv")
map("v", "<A-k>", ":m '<-2<cr>gv=gv")

-- https://github.com/mhinz/vim-galore#saner-behavior-of-n-and-n
map({ "n", "x", "o" }, "n", "'Nn'[v:searchforward]", { expr = true })
map({ "n", "x", "o" }, "N", "'nN'[v:searchforward]", { expr = true })

-- Add undo break
map("i", ",", ",<C-g>u")
map("i", ".", ".<C-g>u")
map("i", ";", ";<C-g>u")

-- Add a comment above / below
map("n", "gco", "o<esc>Vcx<esc><cmd>normal gcc<cr>fxa<bs>")
map("n", "gcO", "O<esc>Vcx<esc><cmd>normal gcc<cr>fxa<bs>")

-- }}}
-- Commands {{{

-- Strip traling spaces
vim.api.nvim_create_user_command("StripTrailingWhitespace", "call functions#StripTrailingWhitespace()", {})

-- Delete a buffer without closing the window
vim.api.nvim_create_user_command("BQ", "bp | sp | bn | bd", {})

-- Call the Vimgrepall functions
vim.api.nvim_create_user_command("GrepAll", "call functions#Vimgrepall(<f-args>)", { nargs = 1 })

-- }}}
-- Abbreviations {{{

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

-- }}}
