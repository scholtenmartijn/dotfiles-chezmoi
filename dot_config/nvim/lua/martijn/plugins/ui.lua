local icons = Martijn.icons
local lualine_utils = require("martijn.utils.lualine")
local lazygit_utils = require("martijn.utils.lazygit")

-- Neovim sets 'background' from the terminal, also when the terminal switches while Neovim runs.
local diffs = {
	dark = {
		add = "#0a3a12",
		add_word = "#1b5e20",
		delete = "#4d0f18",
		delete_word = "#86202c",
		change = "#0c2a3f",
		text = "#1f4367",
	},
	light = {
		add = "#d3efcf",
		add_word = "#a8dda4",
		delete = "#fcdcd9",
		delete_word = "#f5b3af",
		change = "#dde8ee",
		text = "#c5dcee",
	},
}

-- The same colors as the Ghostty theme "Solarized Light - Vivid". The plugin's light colors are too pale.
local light = {
	fg = "#2c4148",
	base0 = "#2c4148",
	base1 = "#1f363e",
	base00 = "#506167",
	base01 = "#576a71",
	red = "#c72421",
	orange = "#b34213",
	yellow = "#826200",
	green = "#5e6c00",
	cyan = "#1e726c",
	blue = "#1d6ba2",
	violet = "#585dbc",
	magenta = "#bd2971",
}

-- Vivid is the nvim counterpart of the Ghostty theme "Solarized Dark - Vivid". Accents differ a little.
require("solarized-osaka").setup({
	style = "vivid",
	transparent = true,
	on_colors = function(colors)
		if vim.o.background ~= "light" then
			return
		end
		for name, hex in pairs(light) do
			colors[name] = hex
			if colors[name .. "500"] then
				colors[name .. "500"] = hex
			end
		end
		colors.error, colors.warning, colors.info = light.red, light.yellow, light.blue
		colors.hint, colors.todo, colors.fg_float = light.cyan, light.violet, light.fg
	end,
	-- Clear green and red for diffs, the same as in the Claude Code theme. The default is dark teal and red.
	on_highlights = function(hl)
		local diff = diffs[vim.o.background]
		hl.DiffAdd = { bg = diff.add }
		hl.DiffDelete = { bg = diff.delete }
		hl.DiffChange = { bg = diff.change }
		hl.DiffText = { bg = diff.text, bold = true }
		hl.MiniDiffOverAdd = { bg = diff.add }
		hl.MiniDiffOverDelete = { bg = diff.delete }
		hl.MiniDiffOverContext = { bg = diff.delete }
		hl.MiniDiffOverContextBuf = { bg = diff.add }
		hl.MiniDiffOverChange = { bg = diff.delete_word, bold = true }
		hl.MiniDiffOverChangeBuf = { bg = diff.add_word, bold = true }
		if vim.o.background == "light" then
			hl.LineNr = { fg = "#7d7a5c" }
			hl.FloatBorder = { fg = light.base01, bg = "#ffffff" }
			hl.CursorLine = { bg = "#eee8d5" }
			hl.Visual = { bg = "#ddd6c1" }
			hl.PmenuSel = { fg = light.base1, bg = diff.text, bold = true }
		end
	end,
})
vim.cmd.colorscheme("solarized-osaka")

-- Show pending keys after <leader>, g, [, ], s and ;.
require("which-key").setup({
	preset = "helix",
	spec = {
		{ "<leader>c", group = "code" },
		{ "<leader>d", group = "diff" },
		{ "<leader>g", group = "git" },
		{ "<leader>i", group = "inbox" },
		{ "<leader>u", group = "toggle" },
		{ "<leader>y", group = "yank path" },
		{ ";", group = "pickers" },
	},
})

require("mini.icons").setup()
require("mini.icons").mock_nvim_web_devicons()

-- Custom tabline. set_own_highlights() below sets its colors.
vim.o.showtabline = 1
vim.o.tabline = "%!v:lua.require('martijn.utils.tabline').render()"

require("snacks").setup({
	indent = { enabled = true },
	scroll = { enabled = false },
	picker = {
		enabled = true,
		sources = {
			files = { hidden = true },
			grep = { hidden = true },
		},
		layouts = {
			default = { layout = { width = 0.9, height = 0.9 } },
		},
	},
	notifier = { enabled = true },
	statuscolumn = { enabled = true },
	words = { enabled = true },
	lazygit = {
		enabled = true,
		configure = true, -- auto-sets nvim-remote preset & syncs theme
		config = {
			-- Open files selected in lazygit in the pane it was launched from,
			-- instead of the nvim-remote preset's new tab. See utils/lazygit.lua.
			os = {
				edit = lazygit_utils.edit_command(),
				editAtLine = lazygit_utils.edit_command({ at_line = true }),
			},
		},
		theme = {
			activeBorderColor = { fg = "WarningMsg", bold = true },
		},
	},
})

require("tiny-cmdline").setup({
	position = {
		y = "20%",
	},
})

require("lualine").setup({
	options = {
		theme = "auto",
		globalstatus = true,
		disabled_filetypes = { statusline = { "dashboard", "alpha", "ministarter", "snacks_dashboard" } },
		refresh = {
			events = {
				"WinEnter",
				"BufEnter",
				"BufWritePost",
				"SessionLoadPost",
				"FileChangedShellPost",
				"VimResized",
				"Filetype",
				"CursorMoved",
				"CursorMovedI",
				"ModeChanged",
				-- Macro
				"RecordingEnter",
				"RecordingLeave",
			},
		},
	},
	sections = {
		lualine_a = { "mode" },
		lualine_b = { "branch" },

		lualine_c = {
			lualine_utils.root_dir(),
			{ "filetype", icon_only = true, separator = "", padding = { left = 1, right = 0 } },
			{
				lualine_utils.pretty_path({
					length = 0,
					relative = "cwd",
					modified_hl = "MatchParen",
					directory_hl = "",
					filename_hl = "Bold",
					modified_sign = "",
					readonly_icon = " 󰌾 ",
				}),
			},
		},
		lualine_x = {
			lualine_utils.macro_recording(),
			{
				"diagnostics",
				symbols = {
					error = icons.diagnostics.Error,
					warn = icons.diagnostics.Warn,
					info = icons.diagnostics.Info,
					hint = icons.diagnostics.Hint,
				},
			},
			{
				"diff",
				symbols = {
					added = icons.git.added,
					modified = icons.git.modified,
					removed = icons.git.removed,
				},
				source = function()
					local gitsigns = vim.b.gitsigns_status_dict
					if gitsigns then
						return {
							added = gitsigns.added,
							modified = gitsigns.changed,
							removed = gitsigns.removed,
						}
					end
				end,
			},
		},
		lualine_y = {
			{ "progress", separator = " ", padding = { left = 1, right = 1 } },
		},
		lualine_z = {
			{ "location", padding = { left = 1, right = 1 } },
		},
	},
})

-- Blue badge for a modified buffer in incline. Set again after a switch between dark and light.
local function set_own_highlights()
	local colors = require("solarized-osaka.colors").setup()
	vim.api.nvim_set_hl(0, "InclineModified", { fg = colors.base04, bg = colors.blue, bold = true })
	require("martijn.utils.tabline").setup()
end
set_own_highlights()
vim.api.nvim_create_autocmd("ColorScheme", {
	group = vim.api.nvim_create_augroup("martijn_highlights", { clear = true }),
	callback = set_own_highlights,
})

require("incline").setup({
	window = {
		margin = { vertical = 0, horizontal = 1 },
		zindex = 10,
	},
	hide = {
		cursorline = "smart",
	},
	render = function(props)
		local filename = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(props.buf), ":t")
		local icon, hl = MiniIcons.get("file", filename)
		-- A modified buffer gets a blue badge, as a hint of color.
		if vim.bo[props.buf].modified then
			return { { " [+] " .. icon .. " " .. filename .. " ", group = "InclineModified" } }
		end
		return { { icon, group = hl }, { " " }, { filename } }
	end,
})

require("codediff").setup({
	highlights = { char_insert = "MiniDiffOverChangeBuf", char_delete = "MiniDiffOverChange" },
	explorer = {
		width = 50,
		auto_open_on_cursor = true,
		view_mode = "tree", -- "list" or "tree"
		line_stats = {
			enabled = true,
		},
	},
	diff = {
		compact = true,
		compact_context_lines = 8,
		compact_sync_folds = true, -- open/close folds in both panes together
	},
	keymaps = {
		view = {},
	},
})

vim.diagnostic.config({
	underline = true,
	update_in_insert = false,
	virtual_text = {
		spacing = 4,
		source = "if_many",
		prefix = "●",
		format = function(diagnostic)
			return string.format("%s (%s: %s)", diagnostic.message, diagnostic.source, diagnostic.code)
		end,
	},
	severity_sort = true,
	signs = {
		text = {
			[vim.diagnostic.severity.ERROR] = icons.diagnostics.Error,
			[vim.diagnostic.severity.WARN] = icons.diagnostics.Warn,
			[vim.diagnostic.severity.HINT] = icons.diagnostics.Hint,
			[vim.diagnostic.severity.INFO] = icons.diagnostics.Info,
		},
	},
})

-- Hidden by default: Neovim is mostly a diff viewer. <leader>ud shows them.
vim.diagnostic.enable(false)
