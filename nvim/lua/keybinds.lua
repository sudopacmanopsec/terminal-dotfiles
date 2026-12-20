-- EXPLORER
vim.keymap.set("n", "<leader>cd", vim.cmd.Ex)

vim.keymap.set("n", "<leader>o", function()
    require("oil").open(nil, {
        vertical = true,
        split = "topleft",
    })
end, { desc = "Open Oil" })

-- BUFFERS
vim.keymap.set("n", "<leader>b", "<cmd>Pick buffers<CR>")
vim.keymap.set("n", "<Tab>", "<cmd>bnext<CR>")
vim.keymap.set("n", "<S-Tab>", "<cmd>bprevious<CR>")
vim.keymap.set("n", "<leader>x", "<cmd>bdelete<CR>")

-- MINIPICK
vim.keymap.set("n", "<leader>fg", MiniPick.builtin.grep_live, { desc = "Live grep" })
vim.keymap.set("n", "<leader>fb", MiniPick.builtin.buffers, { desc = "Find buffers" })
vim.keymap.set("n", "<leader>fh", MiniPick.builtin.help, { desc = "Help tags" })
vim.keymap.set("n", "<leader>fr", MiniPick.builtin.resume, { desc = "Resume picker" })
vim.keymap.set("n", "<leader>ff", function()
    MiniPick.builtin.files({
        source = {
            cwd = vim.fn.expand("~"),
        },
    })
end, { desc = "Find files from home" })

--MINIFILES
vim.keymap.set("n", "<leader>e", function()
    local MiniFiles = require("mini.files")

    if MiniFiles.close() == nil then
        MiniFiles.open(vim.api.nvim_buf_get_name(0), true)
    end
end, { desc = "Toggle File Explorer" })

-- DIR
vim.keymap.set("n", "<leader>l", function()
    require("dir").open()
end, { desc = "Open directory explorer" })

-- LSP
vim.keymap.set("n", "<leader>lf", vim.lsp.buf.format, {
    desc = "LSP Format",
})

-- THEME PICKER
vim.keymap.set("n", "<leader>ct", "<cmd>ThemeHub<CR>", {
    desc = "Choose colorscheme",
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
