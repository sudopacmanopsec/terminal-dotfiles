-- THEME

vim.cmd.colorscheme("lume")

-- GENERAL HIGHLIGHTS
vim.api.nvim_set_hl(0, "Directory", { bg = "NONE" })
vim.api.nvim_set_hl(0, "SignColumn", { bg = "NONE" })
vim.api.nvim_set_hl(0, "Normal", { bg = "NONE" })
vim.api.nvim_set_hl(0, "NormalFloat", { bg = "NONE" })
vim.api.nvim_set_hl(0, "LineNr", { bg = "NONE" })

require("mini.files").setup({
    options = {
        use_as_default_explorer = false,
    },

    windows = {
        preview = true,
        width_focus = 30,
        width_nofocus = 20,
        width_preview = 40,
    },

    mappings = {
        go_in = "l",
        go_in_plus = "<CR>",
    },
})

-- LUALINE
require("lualine").setup({
    options = {
        theme = "auto",
        component_separators = {
            left = "",
            right = "",
        },
        section_separators = {
            left = "",
            right = "",
        },
    },
    sections = {
        lualine_a = { "mode" },
        lualine_b = { "branch", "diff", "diagnostics" },
        lualine_c = { "filename" },
        lualine_x = { "encoding", "fileformat", "filetype" },
        lualine_y = { "progress" },
        lualine_z = { "location" },
    },
})


-- INDENT BLANKLINE
local hooks = require("ibl.hooks")

hooks.register(hooks.type.HIGHLIGHT_SETUP, function()
    vim.api.nvim_set_hl(0, "IblIndent", { fg = "#3d59a1" })
    vim.api.nvim_set_hl(0, "IblScope", { fg = "#41a6b5" })
end)

require("ibl").setup({
    indent = {
        char = "│",
        highlight = "IblIndent",
    },
    scope = {
        char = "│",
        highlight = "IblScope",
        show_start = false,
        show_end = false,
    },
})

-- MINI PICK
require("mini.pick").setup()

-- MINI VISITS (HARPOON-LIKE FILE MARKS)
require("mini.visits").setup()

-- MINI MISC
-- MINI MOVE
require("mini.move").setup({
    mappings = {
        left = "<M-h>",
        right = "<M-l>",
        down = "<M-j>",
        up = "<M-k>",

        line_left = "<M-h>",
        line_right = "<M-l>",
        line_down = "<M-j>",
        line_up = "<M-k>",
    },

    options = {
        reindent_linewise = true,
    },
})

-- MINI TRAILSPACE
require("mini.trailspace").setup()

-- HIGHLIGHT COLORS
require("nvim-highlight-colors").setup({
    render = "background",
})

-- NVIM CMP
local cmp = require("cmp")

cmp.setup({
    snippet = {
        expand = function(args)
            vim.snippet.expand(args.body)
        end,
    },

    enabled = function()
        return vim.bo.buftype ~= "prompt"
    end,

    preselect = cmp.PreselectMode.None,

    completion = {
        completeopt = "menu,menuone,noinsert",
        autocomplete = {
            cmp.TriggerEvent.TextChanged,
            cmp.TriggerEvent.InsertEnter,
        },
    },

    performance = {
        debounce = 60,
        throttle = 30,
        fetching_timeout = 200,
        max_view_entries = 50,
    },

    window = {
        completion = cmp.config.window.bordered(),
        documentation = cmp.config.window.bordered(),
    },

    experimental = {
        ghost_text = false,
    },

    mapping = cmp.mapping.preset.insert({
        ["<CR>"] = cmp.mapping.confirm({
            select = false,
            behavior = cmp.ConfirmBehavior.Insert,
        }),

        ["<C-e>"] = cmp.mapping.abort(),
        ["<C-Space>"] = cmp.mapping.complete(),

        ["<C-n>"] = cmp.mapping.select_next_item(),
        ["<C-p>"] = cmp.mapping.select_prev_item(),

        ["<C-f>"] = cmp.mapping.scroll_docs(4),
        ["<C-u>"] = cmp.mapping.scroll_docs(-4),

        ["<Tab>"] = cmp.mapping(function(fallback)
            if cmp.visible() then
                cmp.select_next_item()
            elseif vim.snippet.active({ direction = 1 }) then
                vim.snippet.jump(1)
            else
                fallback()
            end
        end, { "i", "s" }),

        ["<S-Tab>"] = cmp.mapping(function(fallback)
            if cmp.visible() then
                cmp.select_prev_item()
            elseif vim.snippet.active({ direction = -1 }) then
                vim.snippet.jump(-1)
            else
                fallback()
            end
        end, { "i", "s" }),
    }),

    sources = cmp.config.sources({
        { name = "nvim_lsp", priority = 1000 },
        { name = "path",     priority = 750 },
    }, {
        {
            name = "buffer",
            keyword_length = 3,
            priority = 250,
        },
    }),

    sorting = {
        priority_weight = 2,
        comparators = {
            cmp.config.compare.offset,
            cmp.config.compare.exact,
            cmp.config.compare.score,
            cmp.config.compare.recently_used,
            cmp.config.compare.locality,
            cmp.config.compare.kind,
            cmp.config.compare.sort_text,
            cmp.config.compare.length,
            cmp.config.compare.order,
        },
    },
})

-- COMMAND-LINE COMPLETION
cmp.setup.cmdline({ "/", "?" }, {
    mapping = cmp.mapping.preset.cmdline(),
    sources = {
        { name = "buffer" },
    },
})

cmp.setup.cmdline(":", {
    mapping = cmp.mapping.preset.cmdline(),
    sources = cmp.config.sources({
        { name = "path" },
    }, {
        { name = "cmdline" },
    }),
})
