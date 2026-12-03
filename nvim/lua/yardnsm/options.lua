-- Options
--
-- Loaded before the plugins, so they can rely on these. Anything that matches Neovim's defaults is
-- not set here (see `:h vim-differences`).

local opt = vim.opt

-- General

vim.g.mapleader = " "
vim.g.maplocalleader = " "

opt.modelines = 1                     -- enable modelines

-- Editor

opt.mouse = "nv"
opt.mousemodel = "popup"

opt.number = true                     -- show line numbers
opt.relativenumber = true             -- set relative numbers
opt.linebreak = true                  -- wraps between words
opt.textwidth = 100                   -- cuz percision matter
opt.list = true                       -- show invisibles
opt.scrolloff = 8                     -- allows to scroll of the screen
opt.backspace = "indent"              -- INSERT is for INSERT, not DELETE

opt.cursorline = true                 -- highlight current line (may cause vim to be slower)
opt.colorcolumn = "+0"                -- make the 'colorcolumn' same as 'textwidth'

opt.report = 0                        -- always display the count of lines yanked or deleted on the message line

-- Invisibles
-- See also ./autocommands.lua for the listchars change based on expandtab
opt.showbreak = "↪"
opt.listchars = { tab = "» ", space = " ", eol = " ", trail = "·", nbsp = "_" } -- ¬

-- Change the split border, and make diff mode look better
opt.fillchars = { eob = " ", vert = "│", diff = "╱" } -- ┃

-- Global status line
opt.laststatus = 3

-- Default border for floating windows (e.g. LSP hover). Plugins that set their own border use
-- `float_borders_style` from ./utils.lua, which reads this
opt.winborder = "rounded"

-- Colors and Syntax

opt.background = "dark"               -- assume a dark background (instead of asking the terminal)
opt.termguicolors = true              -- use true colors in the treminal

-- Highlight conflict markerts
vim.fn.matchadd("Error", [[^\(<\|=\|>\)\{7\}\([^=].\+\)\?$]])

-- Folding

opt.foldmethod = "indent"             -- base folds on indentation by default
opt.foldlevelstart = 10               -- open most folds by default
opt.foldnestmax = 10                  -- max nested folds

-- Search

opt.smartcase = true                  -- if caps, watch case
opt.ignorecase = true                 -- ignore case if all lowercase
opt.gdefault = true                   -- make search and replace global for the line
opt.inccommand = "split"              -- shows the effects of the substitute command incrementally, as you type

-- Use `rg` for `:grep`
opt.grepprg = "rg --vimgrep --smart-case --hidden --glob=!.git"

-- Indent

-- Default to 2 spaces indentation

opt.smartindent = true
opt.expandtab = true                  -- use spaces
opt.shiftround = true                 -- round indent to multiplies of shiftwidth

opt.shiftwidth = 2                    -- for `>>`, `<<`, `==`
opt.softtabstop = 2                   -- number of spaces in <tab> when editing
opt.tabstop = 2                       -- number of *visual* spaces per <tab>

-- File system

-- opt.backup = false                    -- disable backups
-- opt.swapfile = false                  -- disable swaps

-- Misc

opt.lazyredraw = true                 -- don't redraw while performing macros
opt.winhighlight = "Normal:Normal"

opt.splitbelow = true                 -- split below by default
opt.splitright = true                 -- split right by default

opt.shortmess:append("cI")            -- do not show completion-menu messages + :intro message

opt.updatetime = 300
