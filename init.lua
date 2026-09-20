vim.g.mapleader = "\x20"
vim.g.maplocalleader = "\x20"
vim.g.have_nerd_font = true

local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
    vim.fn.system({
        "git",
        "clone",
        "--filter=blob:none",
        "https://github.com/folke/lazy.nvim.git",
        "--branch=stable",
        lazypath,
    })
end
vim.opt.rtp:prepend(lazypath)

vim.g.loaded_python3_provider = 0
vim.g.loaded_ruby_provider = 0
vim.g.loaded_node_provider = 0
vim.g.loaded_perl_provider = 0

vim.opt.clipboard = "unnamedplus"
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.tabstop = 4
vim.opt.shiftwidth = 4
vim.opt.expandtab = true
vim.opt.mouse = "a"
vim.opt.updatetime = 250
vim.opt.timeoutlen = 300
vim.opt.signcolumn = "yes"
vim.opt.splitbelow = true
vim.opt.splitright = true
vim.opt.cursorline = true
vim.opt.undofile = true
vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.termguicolors = true

vim.opt.fillchars = {
    eob = " ",
    vert = "│",
    horiz = "─",
    verthoriz = "┼",
    vertleft = "┤",
    vertright = "├",
    horizup = "┴",
    horizdown = "┬",
}

local function safe_map(mode, lhs, rhs, opts)
    if type(lhs) ~= "string" or lhs == "" then return end
    vim.keymap.set(mode, lhs, rhs, opts)
end

safe_map("n", "e", function()
    require("neo-tree.command").execute({ toggle = true, action = "focus" })
end, { desc = "Toggle Explorer", silent = true })

safe_map("n", "", function()
    require("neo-tree.command").execute({ toggle = true, action = "focus" })
end, { desc = "Toggle Explorer", silent = true })

safe_map("n", "c", "bdelete", { desc = "Close Buffer", silent = true })
safe_map("n", "ff", "Telescope find_files", { desc = "Find Files", silent = true })
safe_map("n", "fg", "Telescope live_grep", { desc = "Search in Code", silent = true })
safe_map("n", "", "BufferLineCyclePrev", { desc = "Previous Buffer", silent = true })
safe_map("n", "", "BufferLineCycleNext", { desc = "Next Buffer", silent = true })

vim.diagnostic.config({
    virtual_text = { prefix = "■" },
    signs = {
        text = {
            [vim.diagnostic.severity.ERROR] = " ",
            [vim.diagnostic.severity.WARN]  = " ",
            [vim.diagnostic.severity.HINT]  = "󰌵 ",
            [vim.diagnostic.severity.INFO]  = " ",
        },
    },
    underline = true,
    update_in_insert = false,
    severity_sort = true,
    float = { border = "rounded", source = "always" },
})

vim.api.nvim_create_autocmd("LspAttach", {
    callback = function(args)
        local client = vim.lsp.get_client_by_id(args.data.client_id)
        if client and client:supports_method("textDocument/inlayHint") then
            vim.lsp.inlay_hint.enable(true, { bufnr = args.buf })
        end
        local opts = { buffer = args.buf, silent = true }
        safe_map("n", "gd", vim.lsp.buf.definition, opts)
        safe_map("n", "K", vim.lsp.buf.hover, opts)
        safe_map("n", "gl", vim.diagnostic.open_float, opts)
        safe_map("n", "ca", vim.lsp.buf.code_action, opts)
    end,
})

require("lazy").setup({
    { "nvim-lua/plenary.nvim", lazy = true },
    { "MunifTanjim/nui.nvim", lazy = true },
    { "nvim-tree/nvim-web-devicons", lazy = true, opts = { color_icons = true, default = true } },

    {
        "folke/tokyonight.nvim",
        lazy = false,
        priority = 1000,
        opts = {
            style = "night",
            transparent = true,
            terminal_colors = true,
            styles = {
                comments = { italic = true },
                keywords = { italic = true },
                functions = { bold = true },
                variables = {},
                sidebars = "transparent",
                floats = "transparent",
            },
            on_highlights = function(hl, c)
                hl.BufferLineFill = { bg = c.none }
                hl.BufferLineBackground = { bg = c.none }
                hl.NeoTreeNormal = { bg = c.none }
                hl.NeoTreeNormalNC = { bg = c.none }
                hl.NormalFloat = { bg = c.none }
                hl.FloatBorder = { bg = c.none, fg = c.border_highlight }
                hl.Pmenu = { bg = c.none }
            end,
        },
        config = function(_, opts)
            require("tokyonight").setup(opts)
            vim.cmd.colorscheme("tokyonight")
        end,
    },

    {
        "folke/noice.nvim",
        event = "VeryLazy",
        dependencies = { "MunifTanjim/nui.nvim", "rcarriga/nvim-notify" },
        opts = {
            lsp = {
                override = {
                    ["vim.lsp.util.convert_input_to_markdown_lines"] = true,
                    ["vim.lsp.util.stylize_markdown"] = true,
                    ["cmp.entry.get_documentation"] = true,
                },
            },
            presets = {
                bottom_search = true,
                command_palette = true,
                long_message_to_split = true,
                inc_rename = false,
                lsp_doc_border = true,
            },
        },
    },

    {
        "nvim-neo-tree/neo-tree.nvim",
        branch = "v3.x",
        lazy = false,
        dependencies = { "nvim-lua/plenary.nvim", "nvim-tree/nvim-web-devicons", "MunifTanjim/nui.nvim" },
        config = function()
            require("neo-tree").setup({
                popup_border_style = "rounded",
                enable_diagnostics = true,
                filesystem = {
                    filtered_items = {
                        visible = true,
                        hide_dotfiles = false,
                        hide_gitignored = false,
                    },
                    follow_current_file = { enabled = true },
                    use_libuv_file_watcher = true,
                },
            })
        end,
    },

    {
        "nvim-telescope/telescope.nvim",
        dependencies = { "nvim-lua/plenary.nvim" },
        opts = {
            defaults = {
                prompt_prefix = "   ",
                selection_caret = " ",
                sorting_strategy = "ascending",
                layout_config = { horizontal = { prompt_position = "top", results_width = 0.8 } },
            },
        },
    },

    {
        "saghen/blink.cmp",
        version = "*",
        dependencies = { "nvim-tree/nvim-web-devicons", "rafamadriz/friendly-snippets" },
        opts = {
            keymap = { preset = "super-tab" },
            appearance = {
                use_nvim_cmp_as_default = true,
                nerd_font_variant = "normal",
            },
            signature = { enabled = true, window = { border = "rounded" } },
            completion = {
                documentation = { auto_show = true, auto_show_delay_ms = 250, window = { border = "rounded" } },
                menu = { border = "rounded" },
            },
            sources = { default = { "lsp", "path", "snippets", "buffer" } },
        },
    },

    {
        "stevearc/conform.nvim",
        event = { "BufWritePre" },
        opts = {
            formatters_by_ft = {
                rust = { "rustfmt", lsp_format = "fallback" },
                lua = { "stylua" },
            },
            format_on_save = { timeout_ms = 500, lsp_format = "fallback" },
        },
    },

    {
        "nvim-treesitter/nvim-treesitter",
        build = ":TSUpdate",
        event = { "BufReadPost", "BufNewFile" },
        opts = {
            ensure_installed = { "rust", "toml", "bash", "lua", "c", "markdown", "markdown_inline" },
            highlight = { enable = true },
            indent = { enable = true },
        },
    },

    {
        "mrcjkb/rustaceanvim",
        version = "^5",
        lazy = false,
        ft = { "rust" },
        init = function()
            vim.g.rustaceanvim = function()
                local capabilities = {}
                local ok, blink = pcall(require, "blink.cmp")
                if ok then capabilities = blink.get_lsp_capabilities() end
                return {
                    server = {
                        capabilities = capabilities,
                        default_settings = {
                            ["rust-analyzer"] = {
                                cargo = { allFeatures = true, buildScripts = { enable = true } },
                                checkOnSave = { command = "clippy", allTargets = false },
                            },
                        },
                    },
                }
            end
        end,
    },

    {
        "nvim-lualine/lualine.nvim",
        config = function()
            local custom_theme = require("lualine.themes.tokyonight")
            for _, mode in pairs({ "normal", "insert", "visual", "command", "replace", "inactive" }) do
                if custom_theme[mode] and custom_theme[mode].c then custom_theme[mode].c.bg = "NONE" end
            end
            require("lualine").setup({
                options = {
                    theme = custom_theme,
                    globalstatus = true,
                    disabled_filetypes = { statusline = { "neo-tree", "lazy" } },
                },
                sections = {
                    lualine_l = { 'branch', 'diff', 'diagnostics' },
                    lualine_c = { 'filename' },
                    lualine_x = { 
                        {
                            "filesize",
                            icon = "󰯉", 
                            color = { fg = "#7aa2f7" }, 
                        },
                        "encoding", 
                        "fileformat", 
                        "filetype" 
                    },
                }
            })
        end,
    },

    {
        "akinsho/bufferline.nvim",
        version = "*",
        opts = {
            options = {
                mode = "buffers",
                separator_style = "thin",
                indicator = {
                    style = "icon",
                    icon = "▎",
                },
                buffer_close_icon = "󰅖",
                modified_icon = "●",
                close_icon = "",
                left_trunc_marker = "",
                right_trunc_marker = "",
                max_name_length = 18,
                max_prefix_length = 15,
                tab_size = 18,
                diagnostics = "nvim_lsp",
                diagnostics_indicator = function(count, level, diagnostics_dict, context)
                    local icon = level:match("error") and " " or " "
                    return " " .. icon .. count
                end,
                offsets = {
                    {
                        filetype = "neo-tree",
                        text = "Explorer",
                        text_align = "left",
                        separator = true,
                    },
                },
                always_show_bufferline = true,
                auto_toggle_bufferline = true,
            },
        },
    },

    { "windwp/nvim-autopairs", event = "InsertEnter", config = true },
    {
        "lewis6991/gitsigns.nvim",
        event = { "BufReadPre", "BufNewFile" },
        opts = { signs = { add = { text = "▎" }, change = { text = "▎" }, delete = { text = "" } } },
    },
})

