-- Basic autocommands
local augroup = vim.api.nvim_create_augroup("UserConfig", {})

-- Turn off paste mode when leaving insert
vim.api.nvim_create_autocmd("InsertLeave", {
	group = augroup,
	pattern = "*",
	command = "set nopaste",
})

-- Highlight the current line on only the active buffer
local cursorline_group = vim.api.nvim_create_augroup("CursorLine", { clear = true })
vim.api.nvim_create_autocmd({ "VimEnter", "WinEnter", "BufWinEnter" }, {
	group = cursorline_group,
	pattern = "*",
	command = "setlocal cursorline",
})
vim.api.nvim_create_autocmd("WinLeave", {
	group = cursorline_group,
	pattern = "*",
	command = "setlocal nocursorline",
})

-- Highlight yanked text
vim.api.nvim_create_autocmd("TextYankPost", {
	group = augroup,
	callback = function()
		vim.highlight.on_yank()
	end,
})

-- Reload buffers that an agent changed on disk.
-- Unsaved buffers are not overwritten: Neovim asks first.
vim.api.nvim_create_autocmd({ "FocusGained", "BufEnter", "CursorHold", "TermLeave" }, {
	group = augroup,
	callback = function()
		if vim.fn.getcmdwintype() == "" then
			vim.cmd("silent! checktime")
		end
	end,
})
local reload_timer = vim.uv.new_timer()
if reload_timer then
	reload_timer:start(1000, 1000, vim.schedule_wrap(function()
		if vim.fn.getcmdwintype() == "" and vim.fn.mode() == "n" then
			vim.cmd("silent! checktime")
		end
	end))
end
vim.api.nvim_create_autocmd("FileChangedShellPost", {
	group = augroup,
	callback = function(ev)
		vim.notify("Reloaded " .. vim.fn.fnamemodify(ev.file, ":."), vim.log.levels.INFO)
	end,
})

-- Markdown: soft wrap and spell check for prose.
vim.api.nvim_create_autocmd("FileType", {
	group = augroup,
	pattern = { "markdown", "gitcommit" },
	callback = function()
		vim.opt_local.wrap = true
		vim.opt_local.linebreak = true
		vim.opt_local.spell = true
		vim.opt_local.spelllang = "en_us"
	end,
})
