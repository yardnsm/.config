-- Options (and leaders) and filetypes first, so plugins can rely on them
require("yardnsm.options")
require("yardnsm.filetypes")

-- Setup plugins and shit
require("yardnsm.lazy")

require("yardnsm.autocommands")
require("yardnsm.keymaps")
require("yardnsm.commands")

-- Setup UI elements
require("yardnsm.ui.statusline")
require("yardnsm.ui.winbar")
require("yardnsm.ui.tabline")

-- More stuff
require("yardnsm.misc.tab-label").setup()
require("yardnsm.misc.match-tag").setup() -- highlight the enclosing tag pair (HTML, XML, JSX)
