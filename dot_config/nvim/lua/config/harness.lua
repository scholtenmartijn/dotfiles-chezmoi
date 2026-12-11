-- Capture a to-do in the client inbox with `harness todo`, without leaving Neovim.
-- The client comes from the current directory, else from $HARNESS_CLIENT.
local M = {}

function M.todo(text)
  if not text or not text:match("%S") then
    return
  end
  local res = vim.system({ "harness", "todo", text }, { text = true }):wait()
  local ok = res.code == 0
  local msg = vim.trim((ok and res.stdout or res.stderr) or "")
  vim.notify(msg ~= "" and msg or "harness todo failed", ok and vim.log.levels.INFO or vim.log.levels.ERROR)
end

function M.prompt()
  vim.ui.input({ prompt = "todo: " }, M.todo)
end

return M
