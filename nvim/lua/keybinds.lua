-- locals
local MiniPick = require("mini.pick")
local MiniVisits = require("mini.visits")

-- DIR
vim.keymap.set("n", "<leader>l", function()
    require("dir").open()
end, { desc = "Open directory explorer" })

-- LSP
vim.keymap.set("n", "<leader>lf", vim.lsp.buf.format, {
    desc = "LSP Format",
})

-- MOVE SELECTED LINES
vim.keymap.set("v", "J", ":m '>+1<CR>gv=gv")
vim.keymap.set("v", "K", ":m '<-2<CR>gv=gv")

-- MOVEMENT
vim.keymap.set("n", "J", "mzJ`z")
vim.keymap.set("n", "<C-d>", "<C-d>zz")
vim.keymap.set("n", "<C-u>", "<C-u>zz")
vim.keymap.set("n", "n", "nzzzv")
vim.keymap.set("n", "N", "Nzzzv")

-- CLIPBOARD
vim.keymap.set("x", "<leader>p", [["_dP]])
vim.keymap.set({ "n", "v" }, "<leader>d", [["_d]])

-- INSERT MODE
vim.keymap.set("i", "<C-c>", "<Esc>")

vim.keymap.set("i", "<C-w>", "<C-o>w")
vim.keymap.set("i", "<C-e>", "<C-o>e")
vim.keymap.set("i", "<C-b>", "<C-o>b")
vim.keymap.set("i", "<C-h>", "<Left>")
vim.keymap.set("i", "<C-j>", "<Down>")
vim.keymap.set("i", "<C-k>", "<Up>")
vim.keymap.set("i", "<C-l>", "<Right>")
vim.keymap.set("i", "<C-S-w>", "<C-o>W")
vim.keymap.set("i", "<C-S-e>", "<C-o>E")
vim.keymap.set("i", "<C-S-b>", "<C-o>B")

-- QUICKFIX
vim.keymap.set("n", "<C-j>", "<cmd>cnext<CR>zz")
vim.keymap.set("n", "<C-k>", "<cmd>cprev<CR>zz")

-- LOCATION LIST
vim.keymap.set("n", "<leader>k", "<cmd>lnext<CR>zz")
vim.keymap.set("n", "<leader>j", "<cmd>lprev<CR>zz")

-- OTHER
vim.keymap.set("n", "Q", "<nop>")

vim.keymap.set("n", "<leader>s",
    [[:s/\<<C-r><C-w>\>//gI<Left><Left><Left>]])

vim.keymap.set("n", "<leader>mm", "<cmd>make<CR>")

-- SOURCE CURRENT FILE
vim.keymap.set("n", "<leader><leader>", "<cmd>source %<CR>")

-- DISABLE ARROW KEYS
for _, key in ipairs({ "<Up>", "<Down>", "<Left>", "<Right>" }) do
    vim.keymap.set({ "n", "i", "v" }, key, "<Nop>")
end
