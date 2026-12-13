-- Review a branch like a pull request: CodeDiff against the merge base with the default branch.
-- The diff also shows uncommitted changes, because CodeDiff compares with the working tree.
local M = {}

local function git(args)
	local res = vim.system(vim.list_extend({ "git" }, args), { text = true }):wait()
	if res.code ~= 0 then
		return nil
	end
	return vim.trim(res.stdout)
end

--- Default branch of origin, else a local main or master.
function M.default_branch()
	local head = git({ "rev-parse", "--abbrev-ref", "origin/HEAD" })
	if head and head ~= "origin/HEAD" then
		return head
	end
	for _, ref in ipairs({ "origin/main", "origin/master", "main", "master" }) do
		if git({ "rev-parse", "--verify", "--quiet", ref }) then
			return ref
		end
	end
	return nil
end

--- Commit where this branch left the default branch.
function M.base()
	local default = M.default_branch()
	return default and git({ "merge-base", default, "HEAD" }), default
end

--- Open CodeDiff of this branch against its merge base.
function M.branch()
	if not git({ "rev-parse", "--is-inside-work-tree" }) then
		vim.notify("review: not inside a git work tree", vim.log.levels.WARN)
		return
	end
	local base, default = M.base()
	if not base then
		vim.notify("review: no default branch found (origin/HEAD, main or master)", vim.log.levels.WARN)
		return
	end
	vim.notify(("review: %s since %s (%s)"):format(git({ "branch", "--show-current" }) or "HEAD", default, base:sub(1, 8)))
	vim.cmd("CodeDiff " .. base)
end

return M
