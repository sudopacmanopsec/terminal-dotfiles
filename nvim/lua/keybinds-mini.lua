local MiniPick = require("mini.pick")
local MiniFiles = require("mini.files")
local MiniVisits = require("mini.visits")

--========================================================--
-- BUFFERS
--========================================================--

vim.keymap.set("n", "<Tab>", "<cmd>bnext<CR>", {
    desc = "Next buffer",
})

vim.keymap.set("n", "<S-Tab>", "<cmd>bprevious<CR>", {
    desc = "Previous buffer",
})

vim.keymap.set("n", "<leader>x", "<cmd>bdelete<CR>", {
    desc = "Delete buffer",
})

vim.keymap.set("n", "<leader>b", MiniPick.builtin.buffers, {
    desc = "Find buffers",
})


--========================================================--
-- MINIPICK
--========================================================--

-- LIVE GREP
vim.keymap.set("n", "<leader>fg", MiniPick.builtin.grep_live, {
    desc = "Live grep",
})

-- HELP
vim.keymap.set("n", "<leader>fh", MiniPick.builtin.help, {
    desc = "Help tags",
})

-- RESUME
vim.keymap.set("n", "<leader>fr", MiniPick.builtin.resume, {
    desc = "Resume picker",
})


--========================================================--
-- FILE SEARCH
--========================================================--

local function pick_files(cwd)
    cwd = vim.fn.fnamemodify(cwd, ":p")

    if vim.fn.isdirectory(cwd) ~= 1 then
        return vim.notify(
            "Invalid directory: " .. cwd,
            vim.log.levels.ERROR
        )
    end

    MiniPick.builtin.files(
        { tool = "rg" },
        {
            source = {
                cwd = cwd,
            },
        }
    )
end

-- HOME DIRECTORY
vim.keymap.set("n", "<leader>ff", function()
    pick_files(vim.fn.expand("~"))
end, {
    desc = "Find files from home",
})

-- CURRENT BUFFER DIRECTORY
vim.keymap.set("n", "<leader>fc", function()
    local file = vim.api.nvim_buf_get_name(0)

    if file == "" then
        return pick_files(vim.fn.getcwd())
    end

    file = vim.fn.fnamemodify(file, ":p")

    local cwd = vim.fn.isdirectory(file) == 1
        and file
        or vim.fs.dirname(file)

    pick_files(cwd)
end, {
    desc = "Find files in current directory",
})


--========================================================--
-- MINIFILES
--========================================================--

-- TOGGLE EXPLORER
vim.keymap.set("n", "<leader>e", function()
    if MiniFiles.close() == nil then
        local file = vim.api.nvim_buf_get_name(0)

        MiniFiles.open(
            file ~= "" and file or nil,
            true
        )
    end
end, {
    desc = "Toggle file explorer",
})


--========================================================--
-- MINIFILES + MINIPICK
--========================================================--

-- Get the directory displayed in a specific MiniFiles buffer
local function get_minifiles_directory(buf)
    local state = MiniFiles.get_explorer_state()

    if state then
        for _, window in ipairs(state.windows) do
            local win_id = window.win_id

            if vim.api.nvim_win_is_valid(win_id)
                and vim.api.nvim_win_get_buf(win_id) == buf then
                return window.path
            end
        end
    end

    -- Fallback: use the parent directory of the entry under cursor
    local entry = MiniFiles.get_fs_entry(buf)

    if entry then
        return vim.fs.dirname(entry.path)
    end

    return nil
end

-- Buffer-local mapping for every MiniFiles directory window
vim.api.nvim_create_augroup("KeybindsMiniFiles", {
    clear = true,
})

vim.api.nvim_create_autocmd("User", {
    pattern = "MiniFilesBufferCreate",
    group = "KeybindsMiniFiles",

    callback = function(args)
        local buf = args.data.buf_id

        vim.keymap.set("n", "<leader>fc", function()
            local cwd = get_minifiles_directory(buf)

            if not cwd then
                return vim.notify(
                    "Could not determine MiniFiles directory",
                    vim.log.levels.ERROR
                )
            end

            vim.notify("Searching: " .. cwd)

            pick_files(cwd)
        end, {
            buffer = buf,
            desc = "Find files in MiniFiles directory",
        })
    end,
})


--========================================================--
-- MINI VISITS (HARPOON)
--========================================================--

-- ADD CURRENT FILE
vim.keymap.set("n", "<leader>ha", function()
    MiniVisits.add_label("harpoon")
end, {
    desc = "Add to Harpoon",
})

-- BROWSE BOOKMARKS
vim.keymap.set("n", "<leader>hh", function()
    MiniVisits.select_path(nil, {
        filter = "harpoon",
    })
end, {
    desc = "Open Harpoon",
})

-- REMOVE CURRENT FILE
vim.keymap.set("n", "<leader>hr", function()
    MiniVisits.remove_label("harpoon")
end, {
    desc = "Remove from Harpoon",
})

--========================================================--
-- MISC
--========================================================--
-- MINI TRAILSPACE

-- Trim trailing whitespace
vim.keymap.set("n", "<leader>tw", function()
    MiniTrailspace.trim()
end, { desc = "Trim trailing whitespace" })

-- Trim trailing empty lines
vim.keymap.set("n", "<leader>tW", function()
    MiniTrailspace.trim_last_lines()
end, { desc = "Trim trailing empty lines" })
