-- REQUIRE(NAME), NAME = LUA/NAME
-- LEADERS
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- OPTIONS
require("options")

-- PLUGINS
require("plugins")
require("plugin-config")

-- LSP
require("lsp")

-- CONFIGURATION
require("keybinds")
require("treesitter")
require("dir").setup()
