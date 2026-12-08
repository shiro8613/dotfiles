
-- ========================================
-- Basic settings
-- ========================================

vim.g.mapleader = " "
vim.g.maplocalleader = " "

vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.termguicolors = true
vim.opt.signcolumn = "yes"

vim.opt.tabstop = 4
vim.opt.shiftwidth = 4
vim.opt.expandtab = true
vim.opt.smartindent = true

vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.clipboard = "unnamedplus"

-- Input latency
vim.opt.timeoutlen = 300
vim.opt.ttimeoutlen = 10

-- Disable netrw
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

-- ========================================
-- Plugins
-- ========================================

vim.pack.add({
    "https://github.com/nvim-tree/nvim-tree.lua",
    "https://github.com/neovim/nvim-lspconfig",
    "https://github.com/nvim-mini/mini.tabline",
    "https://github.com/nvim-mini/mini.bufremove",
})

-- ========================================
-- File explorer
-- ========================================

require("nvim-tree").setup({
    view = {
        width = 30,
        side = "left",
    },
    renderer = {
        group_empty = true,
        icons = {
            show = {
                file = false,
                folder = false,
                folder_arrow = true,
                git = false,
            },
        },
    },
    git = {
        enable = false,
    },
    diagnostics = {
        enable = false,
    },
})

vim.keymap.set("n", "<leader>e", "<cmd>NvimTreeToggle<CR>")
vim.keymap.set("n", "<leader>f", "<cmd>NvimTreeFindFile<CR>")

require("mini.tabline").setup({
    show_icons = false,
})

vim.opt.showtabline = 2
vim.opt.hidden = true

require("mini.bufremove").setup()

-- バッファ間移動
vim.keymap.set("n", "H", "<cmd>bprevious<CR>")
vim.keymap.set("n", "L", "<cmd>bnext<CR>")

-- バッファを閉じる
vim.keymap.set("n", "<leader>bd", function()
    if vim.bo.buflisted then
        require("mini.bufremove").delete(0, false)
    end
end)


-- ========================================
-- Completion
-- ========================================

vim.opt.completeopt = {
    "menu",
    "menuone",
    "noselect",
    "noinsert",
    "popup",
}

vim.opt.autocomplete = true
vim.opt.autocompletedelay = 100

vim.api.nvim_create_autocmd("LspAttach", {
    callback = function(ev)
        local client = vim.lsp.get_client_by_id(ev.data.client_id)

        if client and client:supports_method("textDocument/completion") then
            vim.lsp.completion.enable(true, client.id, ev.buf, {
                autotrigger = false,
            })

            vim.bo[ev.buf].complete = ".,o"
        end
    end,
})

-- ========================================
-- Language servers
-- ========================================

-- C / C++
vim.lsp.config("clangd", {
    cmd = {
        "clangd",
        "--background-index",
    },
})

-- Rust
vim.lsp.config("rust_analyzer", {
    settings = {
        ["rust-analyzer"] = {
            check = {
                command = "clippy",
            },
        },
    },
})

-- CMake
vim.lsp.config("neocmake", {
    init_options = {
        format = {
            enable = true,
        },
        lint = {
            enable = true,
        },
        scan_cmake_in_package = false,
        semantic_token = true,
    },
})

vim.lsp.enable({
    "clangd",
    "rust_analyzer",
    "neocmake"
})

-- ========================================
-- LSP keymaps
-- ========================================

vim.keymap.set("n", "gd", vim.lsp.buf.definition)
vim.keymap.set("n", "gD", vim.lsp.buf.declaration)
vim.keymap.set("n", "gr", vim.lsp.buf.references)
vim.keymap.set("n", "K", vim.lsp.buf.hover)

vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename)
vim.keymap.set("n", "<leader>ca", vim.lsp.buf.code_action)
vim.keymap.set("n", "<leader>d", vim.diagnostic.open_float)

vim.keymap.set("n", "<leader>fm", function()
    vim.lsp.buf.format({ async = true })
end)

-- ========================================
-- Diagnostics
-- ========================================

vim.diagnostic.config({
    virtual_text = true,
    signs = true,
    underline = true,
    update_in_insert = false,
    severity_sort = true,
})

-- ========================================
-- Appearance
-- ========================================

vim.cmd("syntax enable")
vim.cmd("colorscheme habamax")

-- ========================================
-- Control Keymap
-- ========================================

-- ウィンドウ間移動
vim.keymap.set("n", "<C-h>", "<C-w>h")
vim.keymap.set("n", "<C-l>", "<C-w>l")
vim.keymap.set("n", "<C-j>", "<C-w>j")
vim.keymap.set("n", "<C-k>", "<C-w>k")

-- バッファ間移動
vim.keymap.set("n", "<S-h>", "<cmd>bprevious<CR>")
vim.keymap.set("n", "<S-l>", "<cmd>bnext<CR>")

-- Tab：次の補完候補
vim.keymap.set("i", "<Tab>", function()
    return vim.fn.pumvisible() == 1 and "<C-n>" or "<Tab>"
end, { expr = true })

-- Shift + Tab：前の補完候補
vim.keymap.set("i", "<S-Tab>", function()
    return vim.fn.pumvisible() == 1 and "<C-p>" or "<S-Tab>"
end, { expr = true })

-- Enter：補完確定
vim.keymap.set("i", "<CR>", function()
    if vim.fn.pumvisible() == 1
        and vim.fn.complete_info().selected ~= -1 then
        return "<C-y>"
    end
    return "<CR>"
end, { expr = true })
