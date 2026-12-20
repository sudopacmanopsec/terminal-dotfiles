-- REQUIRE(NAME), NAME = LUA/NAME
-- LEADERS
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- OPTIONS
require("options")

-- RIPGREP
vim.env.RIPGREP_CONFIG_PATH = vim.fn.stdpath("config") .. "/ripgrep.conf"

-- PLUGINS
require("plugins")
require("plugin-config")

-- LSP
require("lsp")

-- CONFIGURATION
require("keybinds")
require("keybinds-mini")
require("treesitter")
require("dir").setup()
