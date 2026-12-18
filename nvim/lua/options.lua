-- NUMBERS
vim.opt.number = true
vim.opt.relativenumber = true

-- INDENTATION
vim.opt.tabstop = 4
vim.opt.shiftwidth = 4
vim.opt.autoindent = true
vim.opt.expandtab = true

-- SEARCH
vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.incsearch = true

-- UI
vim.opt.termguicolors = true
vim.opt.background = "dark"
vim.opt.signcolumn = "yes"
vim.opt.cursorline = true
vim.opt.colorcolumn = "80"
vim.opt.scrolloff = 8

-- CLIPBOARD
vim.opt.clipboard:append("unnamedplus")
vim.opt.backspace = "indent,eol,start"

-- SPLITS
vim.opt.splitbelow = true
vim.opt.splitright = true

-- WORDS
vim.opt.iskeyword:append("-")

-- FILES
vim.opt.swapfile = false
vim.opt.backup = false
vim.opt.undodir = vim.fn.expand("~/.vim/undodir")
vim.opt.undofile = true

vim.fn.mkdir(vim.fn.expand("~/.vim/undodir"), "p")

-- PERFORMANCE
vim.opt.updatetime = 50
