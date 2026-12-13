-- Plugins load with the built-in vim.pack (Neovim 0.12 or later).
-- Neovim here is a viewer for agent diffs and an editor for markdown.
local gh = function(x)
	return "https://github.com/" .. x
end

vim.pack.add({
	-- UI
	{ src = gh("catppuccin/nvim"), name = "catppuccin" },
	{ src = gh("nvim-mini/mini.icons") },
	{ src = gh("folke/snacks.nvim") },
	{ src = gh("folke/which-key.nvim") },
	{ src = gh("folke/trouble.nvim") },
	{ src = gh("nvim-lualine/lualine.nvim") },
	{ src = gh("b0o/incline.nvim") },
	{ src = gh("esmuellert/codediff.nvim") },
	{ src = gh("rachartier/tiny-cmdline.nvim") },
	{ src = gh("MeanderingProgrammer/render-markdown.nvim") },
	-- Editor
	{ src = gh("stevearc/conform.nvim") },
	{ src = gh("nvim-treesitter/nvim-treesitter") },
	{ src = gh("mks-h/treesitter-autoinstall.nvim") },
	{ src = gh("nvim-mini/mini.pairs") },
	{ src = gh("nvim-mini/mini.diff") },
	{ src = gh("folke/todo-comments.nvim") },
	{ src = gh("lewis6991/gitsigns.nvim") },
	{ src = gh("linrongbin16/gitlinker.nvim") },
	-- LSP
	{ src = gh("neovim/nvim-lspconfig") },
	{ src = gh("mason-org/mason.nvim") },
	{ src = gh("WhoIsSethDaniel/mason-tool-installer.nvim") },
	-- Util
	{ src = gh("stevearc/oil.nvim") },
})

-- Machine-local plugins: lua/martijn/plugins/local.lua (not in the repo).
if #vim.api.nvim_get_runtime_file("lua/martijn/plugins/local.lua", false) > 0 then
	require("martijn.plugins.local")
end

require("martijn.plugins.ui")
require("martijn.plugins.treesitter")
require("martijn.plugins.editor")
require("martijn.plugins.lsp")
require("martijn.plugins.util")
require("martijn.plugins.keymaps")
