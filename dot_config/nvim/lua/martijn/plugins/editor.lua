require("mini.pairs").setup({
	modes = { insert = true, command = true, terminal = false },
})

require("mini.diff").setup({
	view = {
		-- Show the reference part above the buffer part, as in `git diff`.
		overlay_style = "hunk",
	},
	mappings = {
		-- Same keys as codediff.nvim.
		goto_next = "]c",
		goto_prev = "[c",
	},
})

require("todo-comments").setup()

-- Git integration
require("gitsigns").setup()
require("gitlinker").setup()

-- Formatting: manual only (<leader>f). The agent formats the code it writes.
require("conform").setup({
	default_format_opts = {
		timeout_ms = 3000,
		lsp_format = "fallback",
	},
	formatters_by_ft = {
		markdown = { "prettier" },
		yaml = { "prettier" },
		json = { "prettier" },
		lua = { "stylua" },
		sh = { "shfmt" },
		bash = { "shfmt" },
		zsh = { "shfmt" },
	},
})

-- Markdown: render headings, tables and code blocks in normal mode.
require("render-markdown").setup({
	file_types = { "markdown" },
	completions = { lsp = { enabled = true } },
})
