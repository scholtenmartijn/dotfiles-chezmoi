-- LSP for navigation and diagnostics while you read agent changes.
require("mason").setup()
require("mason-tool-installer").setup({
	ensure_installed = {
		"tree-sitter-cli",
		"gopls",
		"basedpyright",
		"yaml-language-server",
		"terraform-ls",
		"lua-language-server",
		"bash-language-server",
		"marksman",
		"shellcheck",
		"shfmt",
		"stylua",
		"prettier",
	},
	auto_update = false,
	run_on_start = true,
})

vim.lsp.config("*", {
	capabilities = {
		workspace = {
			fileOperations = {
				didRename = true,
				willRename = true,
			},
		},
	},
})

vim.lsp.enable({
	"gopls",
	"basedpyright",
	"yamlls",
	"terraformls",
	"lua_ls",
	"bashls",
	"marksman",
})
