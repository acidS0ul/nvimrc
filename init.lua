-- Bootstrap built-in package manager (Neovim >= 0.12)
-- Replaces lazy.nvim. Plugins are managed by vim.pack (see |vim.pack|).
vim.g.mapleader = " "
vim.g.maplocalleader = "\\"

require("config.pack")

require("config.remap")
require("config.set")
require("config.langmap")
require("config.highlight")
require("config.theme")