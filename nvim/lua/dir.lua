
local M = {}

local api = vim.api
local uv = vim.uv
local state = {}
local ns = api.nvim_create_namespace("dir_highlights")

local config = {
    show_hidden = false,
    sort_dirs_first = true,
}

-- ICONS

local icons = {
    directory = "󰉋 ",
    file = "󰈔 ",
    link = "󰌷 ",
    parent = "󰁝 ",
    current = "󰋜 ",
}

-- HIGHLIGHTS

local function set_highlights()
    api.nvim_set_hl(0, "DirPath", {
        fg = "#bb9af7",
        bold = true,
    })

    api.nvim_set_hl(0, "DirDirectory", {
        fg = "#7aa2f7",
    })

    api.nvim_set_hl(0, "DirParent", {
        fg = "#9d7cd8",
        bold = true,
    })

    api.nvim_set_hl(0, "DirCurrent", {
        fg = "#7dcfff",
        bold = true,
    })
end

-- PATH HELPERS

local function normalize(path)
    return vim.fs.normalize(vim.fn.fnamemodify(path, ":p"))
end

local function get_dir(buf)
    return state[buf] and state[buf].path or vim.fn.getcwd()
end

local function is_directory(path)
    local stat = uv.fs_stat(path)
    return stat and stat.type == "directory"
end

-- READ DIRECTORY

local function read_entries(path, show_hidden)
    local entries = {}

    local ok, err = pcall(function()
        for name, kind in vim.fs.dir(path) do
            if show_hidden or not name:match("^%.") then
                local full_path = path .. "/" .. name
                local link_stat = uv.fs_lstat(full_path)
                local stat = uv.fs_stat(full_path)

                table.insert(entries, {
                    name = name,
                    path = full_path,
                    kind = kind,
                    is_dir = stat and stat.type == "directory",
                    is_link = link_stat and link_stat.type == "link",
                })
            end
        end
    end)

    if not ok then
        return nil, err
    end

    if config.sort_dirs_first then
        table.sort(entries, function(a, b)
            if a.is_dir ~= b.is_dir then
                return a.is_dir
            end

            return a.name:lower() < b.name:lower()
        end)
    else
        table.sort(entries, function(a, b)
            return a.name:lower() < b.name:lower()
        end)
    end

    return entries
end

-- CURRENT ENTRY

local function current_entry(buf)
    local row = api.nvim_win_get_cursor(0)[1]

    if row == 3 then
        return { name = "..", special = "parent" }
    elseif row == 4 then
        return { name = ".", special = "current" }
    end

    local entries = state[buf] and state[buf].entries
    return entries and entries[row - 4] or nil
end

-- RENDER

local function render(buf, keep_cursor)
    if not api.nvim_buf_is_valid(buf) then
        return
    end

    local path = get_dir(buf)
    local entries, err = read_entries(path, state[buf].show_hidden)

    if not entries then
        vim.notify("Directory error: " .. tostring(err), vim.log.levels.ERROR)
        return
    end

    state[buf].entries = entries

    local lines = {
        path,
        "",
        icons.parent .. "../",
        icons.current .. "./",
    }

    for _, entry in ipairs(entries) do
        local icon

        if entry.is_dir then
            icon = icons.directory
        elseif entry.is_link then
            icon = icons.link
        else
            icon = icons.file
        end

        local suffix = entry.is_dir and "/" or ""
        table.insert(lines, icon .. entry.name .. suffix)
    end

    vim.bo[buf].modifiable = true
    api.nvim_buf_set_lines(buf, 0, -1, false, lines)
    vim.bo[buf].modifiable = false

    api.nvim_buf_clear_namespace(buf, ns, 0, -1)

    -- Current path
    api.nvim_buf_add_highlight(buf, ns, "DirPath", 0, 0, -1)

    -- Special entries
    api.nvim_buf_add_highlight(buf, ns, "DirParent", 2, 0, -1)
    api.nvim_buf_add_highlight(buf, ns, "DirCurrent", 3, 0, -1)

    -- Directory names
    for i, entry in ipairs(entries) do
        if entry.is_dir then
            api.nvim_buf_add_highlight(buf, ns, "DirDirectory", i + 3, 0, -1)
        end
    end

    if keep_cursor then
        local target = 3

        for i, entry in ipairs(entries) do
            if entry.name == keep_cursor then
                target = i + 4
                break
            end
        end

        local win = vim.fn.win_findbuf(buf)[1]
        if win then
            api.nvim_win_set_cursor(win, { target, 0 })
        end
    end
end

local function refresh(buf)
    local entry = current_entry(buf)
    render(buf, entry and entry.name)
end

-- BUFFER SETUP

local function setup_buffer(buf, path)
    state[buf] = {
        path = normalize(path),
        entries = {},
        show_hidden = config.show_hidden,
    }

    vim.bo[buf].buftype = "nofile"
    vim.bo[buf].bufhidden = "hide"
    vim.bo[buf].swapfile = false
    vim.bo[buf].modifiable = false
    vim.bo[buf].filetype = "dir"
    vim.bo[buf].buflisted = false

    vim.wo.number = false
    vim.wo.relativenumber = false
    vim.wo.signcolumn = "no"
    vim.wo.cursorline = true
    vim.wo.wrap = false
    vim.api.nvim_win_set_option(0, "winfixwidth", false)
    vim.fn.winrestview({ l = 0 })

    render(buf)
end

-- NAVIGATION

local function open_dir(path)
    path = normalize(path)

    if not is_directory(path) then
        vim.notify("Not a directory: " .. path, vim.log.levels.ERROR)
        return
    end

    local buf = api.nvim_create_buf(false, true)
    api.nvim_win_set_buf(0, buf)
    setup_buffer(buf, path)
end

local parent_dir

local function open_entry()
    local buf = api.nvim_get_current_buf()
    local entry = current_entry(buf)

    if not entry then
        return
    end

    if entry.special == "parent" then
        parent_dir()
        return
    end

    if entry.special == "current" then
        refresh(buf)
        return
    end

    if entry.is_dir then
        open_dir(entry.path)
    else
        vim.cmd.edit(vim.fn.fnameescape(entry.path))
    end
end

parent_dir = function()
    local path = get_dir(api.nvim_get_current_buf())
    local parent = vim.fs.dirname(path)

    if parent and parent ~= path then
        open_dir(parent)
    end
end

-- FILE OPERATIONS

local function create_file()
    local buf = api.nvim_get_current_buf()
    local name = vim.fn.input("New file: ")

    if name == "" then return end

    local path = get_dir(buf) .. "/" .. name

    if uv.fs_stat(path) then
        vim.notify("Already exists: " .. name, vim.log.levels.WARN)
        return
    end

    local file = uv.fs_open(path, "w", 420)

    if file then
        uv.fs_close(file)
        render(buf)
    else
        vim.notify("Could not create file", vim.log.levels.ERROR)
    end
end

local function create_directory()
    local buf = api.nvim_get_current_buf()
    local name = vim.fn.input("New directory: ")

    if name == "" then return end

    local path = get_dir(buf) .. "/" .. name

    if uv.fs_stat(path) then
        vim.notify("Already exists: " .. name, vim.log.levels.WARN)
        return
    end

    if vim.fn.mkdir(path, "p") == 1 then
        render(buf)
    else
        vim.notify("Could not create directory", vim.log.levels.ERROR)
    end
end

local function rename_entry()
    local buf = api.nvim_get_current_buf()
    local entry = current_entry(buf)

    if not entry or entry.special then return end

    local name = vim.fn.input("Rename to: ", entry.name)

    if name == "" or name == entry.name then return end

    local new_path = get_dir(buf) .. "/" .. name

    if uv.fs_stat(new_path) then
        vim.notify("Already exists: " .. name, vim.log.levels.WARN)
        return
    end

    if uv.fs_rename(entry.path, new_path) then
        render(buf, name)
    else
        vim.notify("Could not rename entry", vim.log.levels.ERROR)
    end
end

local function delete_entry()
    local buf = api.nvim_get_current_buf()
    local entry = current_entry(buf)

    if not entry or entry.special then return end

    local answer = vim.fn.confirm("Delete " .. entry.name .. "?", "&Yes\n&No", 2)
    if answer ~= 1 then return end

    local ok

    if entry.is_link then
        ok = uv.fs_unlink(entry.path) ~= nil
    else
        ok = vim.fn.delete(entry.path, "rf") == 0
    end

    if ok then
        render(buf)
    else
        vim.notify("Could not delete entry", vim.log.levels.ERROR)
    end
end

-- OTHER ACTIONS

local function toggle_hidden()
    local buf = api.nvim_get_current_buf()
    state[buf].show_hidden = not state[buf].show_hidden
    render(buf)
end

local function yank_path()
    local buf = api.nvim_get_current_buf()
    local entry = current_entry(buf)

    local path = entry and not entry.special and entry.path or get_dir(buf)
    vim.fn.setreg("+", path)
    vim.notify("Copied: " .. path)
end

-- KEYMAPS

local function mappings(buf)
    local opts = { buffer = buf, silent = true }

    local function map(key, fn, desc)
        vim.keymap.set("n", key, fn, vim.tbl_extend("force", opts, {
            desc = desc,
        }))
    end

    map("<CR>", open_entry, "Open entry")
    map("l", open_entry, "Open entry")
    map("-", parent_dir, "Parent directory")
    map("h", parent_dir, "Parent directory")

    map("q", function()
        vim.cmd.close()
    end, "Close explorer")

    map("a", create_file, "Create file")
    map("A", create_directory, "Create directory")
    map("r", rename_entry, "Rename entry")
    map("d", delete_entry, "Delete entry")

    map(".", toggle_hidden, "Toggle hidden files")
    map("y", yank_path, "Copy path")

    map("~", function()
        open_dir(vim.fn.expand("~"))
    end, "Home directory")

    map("c", function()
        open_dir(vim.fn.getcwd())
    end, "Working directory")

    map("<C-r>", function()
        render(buf)
    end, "Refresh")
end

-- SETUP

function M.open(path)
    open_dir(path or vim.fn.getcwd())
end

function M.setup()
    set_highlights()

    api.nvim_set_hl(0, "Cursor", {
        bg = "NONE",
        fg = "NONE",
        reverse = false,
    })

    vim.api.nvim_create_autocmd("VimEnter", {
        callback = function()
            if vim.fn.argc() == 1 and vim.fn.isdirectory(vim.fn.argv(0)) == 1 then
                local path = vim.fn.argv(0)
                vim.cmd("silent! %argdelete")
                M.open(path)
            end
        end,
    })

    vim.api.nvim_create_autocmd("ColorScheme", {
        callback = set_highlights,
    })

    vim.api.nvim_create_autocmd("FileType", {
        pattern = "dir",
        callback = function(args)
            mappings(args.buf)
        end,
    })

    vim.api.nvim_create_user_command("Dir", function(opts)
        M.open(opts.args ~= "" and opts.args or nil)
    end, {
        nargs = "?",
        complete = "dir",
    })
end

return M

