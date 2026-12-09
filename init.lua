vim.g.mapleader = " "
vim.g.maplocalleader = " "
vim.g.have_nerd_font = true

for _, provider in ipairs({ "python3", "ruby", "node", "perl" }) do
    vim.g["loaded_" .. provider .. "_provider"] = 0
end

local o = vim.o
o.number = true
o.relativenumber = true
o.tabstop = 4
o.shiftwidth = 0
o.softtabstop = -1
o.expandtab = true
o.mouse = "a"
o.updatetime = 200
o.timeoutlen = 250
o.signcolumn = "yes"
o.splitbelow = true
o.splitright = true
o.splitkeep = "screen"
o.cursorline = true
o.undofile = true
o.swapfile = false
o.ignorecase = true
o.smartcase = true
o.scrolloff = 8
o.sidescrolloff = 8
o.wrap = false
o.smoothscroll = true
o.showtabline = 0
o.showmode = false
o.laststatus = 3
o.confirm = true
o.inccommand = "split"
o.pumheight = 12
o.winborder = "rounded"
o.foldmethod = "expr"
o.foldexpr = "v:lua.vim.treesitter.foldexpr()"
o.foldlevelstart = 99
o.foldtext = ""
o.diffopt = "internal,filler,closeoff,indent-heuristic,inline:char,linematch:60"
o.fillchars = "eob: ,vert:│,horiz:─,verthoriz:┼,vertleft:┤,vertright:├,horizup:┴,horizdown:┬"

vim.schedule(function()
    o.clipboard = "unnamedplus"
end)

local nf = vim.fn.nr2char
local icons = {
    error = nf(0xf057) .. " ",
    warn = nf(0xf071) .. " ",
    hint = nf(0xf0eb) .. " ",
    info = nf(0xf05a) .. " ",
    search = nf(0xf002) .. " ",
    caret = nf(0xf054) .. " ",
    file = nf(0xf0bc9),
    rust = nf(0xe7a8),
    chip = nf(0xf2db),
    cpu = nf(0xf4bc),
}

local c_orange = "#ff9e64"
local c_cyan = "#7dcfff"
local c_red = "#f7768e"
local c_blue = "#7aa2f7"

local custom_icons = {
    rs = { icon = icons.rust, color = c_orange, name = "RustCustom" },
    sv = { icon = icons.chip, color = c_cyan, name = "SystemVerilogCustom" },
    svh = { icon = icons.chip, color = c_cyan, name = "SystemVerilogHeaderCustom" },
    v = { icon = icons.chip, color = c_cyan, name = "VerilogCustom" },
    s = { icon = icons.cpu, color = c_red, name = "AsmLowerCustom" },
    S = { icon = icons.cpu, color = c_red, name = "AsmUpperCustom" },
    asm = { icon = icons.cpu, color = c_red, name = "AsmCustom" },
}

vim.api.nvim_create_autocmd("PackChanged", {
    callback = function(ev)
        local data = ev.data
        if data.spec.name == "nvim-treesitter" and (data.kind == "install" or data.kind == "update") then
            if not data.active then
                vim.cmd.packadd("nvim-treesitter")
            end
            vim.cmd("TSUpdate")
        end
    end,
})

vim.g.rustaceanvim = {
    server = {
        default_settings = {
            ["rust-analyzer"] = {
                cargo = { features = {} },
                check = { command = "clippy", allTargets = false },
            },
        },
    },
}

local function gh(repo)
    return "https://github.com/" .. repo
end

vim.pack.add({
    gh("nvim-lua/plenary.nvim"),
    gh("MunifTanjim/nui.nvim"),
    gh("nvim-tree/nvim-web-devicons"),
    gh("folke/tokyonight.nvim"),
    gh("lukas-reineke/indent-blankline.nvim"),
    gh("amrbashir/nvim-docs-view"),
    { src = gh("nvim-neo-tree/neo-tree.nvim"), version = "v3.x" },
    gh("nvim-telescope/telescope.nvim"),
    { src = gh("saghen/blink.cmp"), version = vim.version.range("^1.0.0") },
    gh("rafamadriz/friendly-snippets"),
    gh("stevearc/conform.nvim"),
    { src = gh("nvim-treesitter/nvim-treesitter"), version = "main" },
    gh("mason-org/mason.nvim"),
    gh("mason-org/mason-lspconfig.nvim"),
    gh("neovim/nvim-lspconfig"),
    { src = gh("mrcjkb/rustaceanvim"), version = vim.version.range("^6.0.0") },
    gh("saecki/crates.nvim"),
    gh("mfussenegger/nvim-lint"),
    gh("nvim-lualine/lualine.nvim"),
    gh("windwp/nvim-autopairs"),
    gh("lewis6991/gitsigns.nvim"),
})

require("tokyonight").setup({
    style = "night",
    transparent = true,
    terminal_colors = true,
    styles = {
        comments = { italic = true },
        keywords = { italic = true },
        functions = { bold = true },
        sidebars = "transparent",
        floats = "transparent",
    },
    on_highlights = function(hl, c)
        hl.NeoTreeNormal = { bg = c.none }
        hl.NeoTreeNormalNC = { bg = c.none }
        hl.NormalFloat = { bg = c.none }
        hl.FloatBorder = { bg = c.none, fg = c.border_highlight }
        hl.Pmenu = { bg = c.none }
    end,
})
vim.cmd.colorscheme("tokyonight")

require("nvim-web-devicons").setup({
    color_icons = true,
    default = true,
    override_by_extension = custom_icons,
    override_by_filetype = {
        rust = custom_icons.rs,
        systemverilog = custom_icons.sv,
        verilog = custom_icons.v,
        asm = custom_icons.asm,
    },
})

require("ibl").setup({ indent = { char = "│" } })

require("docs-view").setup({ position = "right", width = 60, update_mode = "auto" })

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
        use_libuv_file_watcher = false,
    },
})

require("telescope").setup({
    defaults = {
        prompt_prefix = icons.search,
        selection_caret = icons.caret,
        sorting_strategy = "ascending",
        layout_config = { horizontal = { prompt_position = "top", results_width = 0.8 } },
    },
})

require("blink.cmp").setup({
    keymap = { preset = "super-tab" },
    appearance = { nerd_font_variant = "normal" },
    signature = { enabled = true },
    completion = {
        documentation = { auto_show = true, auto_show_delay_ms = 200 },
    },
    cmdline = {
        keymap = { preset = "inherit" },
        completion = { menu = { auto_show = true } },
    },
})

require("conform").setup({
    formatters_by_ft = {
        rust = { "rustfmt", lsp_format = "fallback" },
        lua = { "stylua" },
        html = { "prettierd", "prettier", stop_after_first = true },
        css = { "prettierd", "prettier", stop_after_first = true },
        javascript = { "prettierd", "prettier", stop_after_first = true },
        typescript = { "prettierd", "prettier", stop_after_first = true },
        typescriptreact = { "prettierd", "prettier", stop_after_first = true },
        systemverilog = { "verible-verilog-format" },
        verilog = { "verible-verilog-format" },
    },
    format_on_save = { timeout_ms = 1000, lsp_format = "fallback" },
})

local parsers = {
    "rust", "toml", "bash", "lua", "c", "cpp",
    "markdown", "markdown_inline", "json", "yaml",
    "html", "css", "javascript", "typescript", "tsx",
    "asm", "verilog", "systemverilog",
}
require("nvim-treesitter").install(parsers)

vim.api.nvim_create_autocmd("FileType", {
    callback = function(ev)
        pcall(vim.treesitter.start, ev.buf)
    end,
})

require("mason").setup()
require("mason-lspconfig").setup({ automatic_enable = false })

vim.lsp.config("*", {
    capabilities = require("blink.cmp").get_lsp_capabilities(),
})

vim.lsp.config("lua_ls", {
    settings = {
        Lua = {
            runtime = { version = "LuaJIT" },
            diagnostics = { globals = { "vim" } },
            workspace = { checkThirdParty = false },
            telemetry = { enable = false },
        },
    },
})

vim.lsp.enable({ "lua_ls", "html", "cssls", "emmet_ls", "ts_ls", "verible", "asm_lsp" })
vim.lsp.inlay_hint.enable(true)

vim.diagnostic.config({
    virtual_text = { prefix = "■", spacing = 2 },
    signs = {
        text = {
            [vim.diagnostic.severity.ERROR] = icons.error,
            [vim.diagnostic.severity.WARN] = icons.warn,
            [vim.diagnostic.severity.HINT] = icons.hint,
            [vim.diagnostic.severity.INFO] = icons.info,
        },
    },
    severity_sort = true,
    jump = { float = true },
    float = { source = true },
})

vim.api.nvim_create_user_command("RaFeatures", function(cmd)
    for _, client in ipairs(vim.lsp.get_clients({ name = "rust-analyzer" })) do
        local settings = client.settings or client.config.settings
        settings["rust-analyzer"].cargo.features = cmd.fargs
        client:notify("workspace/didChangeConfiguration", { settings = settings })
    end
end, { nargs = "*", desc = "Set rust-analyzer cargo features" })

require("crates").setup({
    lsp = { enabled = true, actions = true, completion = true, hover = true },
})

local lint = require("lint")
lint.linters_by_ft = {
    systemverilog = { "verilator" },
    verilog = { "verilator" },
}
vim.api.nvim_create_autocmd({ "BufWritePost", "BufEnter" }, {
    callback = function()
        if vim.bo.modifiable and lint.linters_by_ft[vim.bo.filetype] then
            lint.try_lint()
        end
    end,
})

local theme = require("lualine.themes.tokyonight")
for _, mode in ipairs({ "normal", "insert", "visual", "command", "replace", "inactive" }) do
    if theme[mode] and theme[mode].c then
        theme[mode].c.bg = "NONE"
    end
end
require("lualine").setup({
    options = {
        theme = theme,
        globalstatus = true,
        disabled_filetypes = { statusline = { "neo-tree", "lazy", "nvim-docs-view" } },
        section_separators = { left = "", right = "" },
        component_separators = { left = "│", right = "│" },
    },
    sections = {
        lualine_a = { "mode" },
        lualine_b = { "branch", "diff", "diagnostics" },
        lualine_c = { "filename" },
        lualine_x = {
            { "filesize", icon = icons.file, color = { fg = c_blue } },
            "encoding",
            "fileformat",
            "filetype",
        },
    },
})

require("nvim-autopairs").setup()

require("gitsigns").setup({
    signs = {
        add = { text = "▎" },
        change = { text = "▎" },
        delete = { text = "▁" },
        topdelete = { text = "▔" },
        changedelete = { text = "▎" },
        untracked = { text = "┆" },
    },
})

vim.api.nvim_create_autocmd("FileType", {
    pattern = { "asm", "fasm", "nasm", "masm", "make" },
    callback = function(ev)
        vim.bo[ev.buf].expandtab = false
        vim.bo[ev.buf].tabstop = 8
    end,
})

vim.api.nvim_create_autocmd("TextYankPost", {
    callback = function()
        vim.hl.on_yank()
    end,
})

vim.api.nvim_create_autocmd("LspAttach", {
    callback = function(ev)
        local function kmap(lhs, rhs, desc)
            vim.keymap.set("n", lhs, rhs, { buffer = ev.buf, desc = desc })
        end
        kmap("gd", vim.lsp.buf.definition, "Goto Definition")
        kmap("gD", vim.lsp.buf.declaration, "Goto Declaration")
    end,
})

local function map(mode, lhs, rhs, desc)
    vim.keymap.set(mode, lhs, rhs, { silent = true, desc = desc })
end

map("n", "<Esc>", "<cmd>nohlsearch<cr>", "Clear Search Highlight")
map("x", "<", "<gv", "Indent Left")
map("x", ">", ">gv", "Indent Right")

map("n", "<leader>e", "<cmd>Neotree toggle<cr>", "Toggle Explorer")
map("n", "<leader>x", "<cmd>bdelete<cr>", "Close Buffer")
map("n", "<leader>ff", "<cmd>Telescope find_files<cr>", "Find Files")
map("n", "<leader>fg", "<cmd>Telescope live_grep<cr>", "Live Grep")
map("n", "<leader>fb", "<cmd>Telescope buffers<cr>", "Buffers")
map("n", "<leader>fh", "<cmd>Telescope help_tags<cr>", "Help Tags")
map("n", "<S-l>", "<cmd>bnext<cr>", "Next Buffer")
map("n", "<S-h>", "<cmd>bprevious<cr>", "Prev Buffer")
map("n", "<leader>dd", "<cmd>DocsViewToggle<cr>", "Toggle Docs View")

map("n", "<C-h>", "<C-w>h", "Window Left")
map("n", "<C-j>", "<C-w>j", "Window Down")
map("n", "<C-k>", "<C-w>k", "Window Up")
map("n", "<C-l>", "<C-w>l", "Window Right")

map("n", "gl", vim.diagnostic.open_float, "Line Diagnostics")
map("n", "<leader>cf", function()
    require("conform").format({ async = true })
end, "Format Buffer")
map("n", "<leader>ci", function()
    vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled())
end, "Toggle Inlay Hints")
map("n", "<leader>pu", function()
    vim.pack.update()
end, "Update Plugins")
