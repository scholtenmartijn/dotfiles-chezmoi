if vim.loader then
	vim.loader.enable()
end

-- _G.dd = function(...)
--     require("util.debug").dump(...)
-- end
-- vim.print = _G.dd

_G.Martijn = require("martijn.utils")
require("martijn.config.options")
require("martijn.config.keymaps")
require("martijn.config.autocmds")
require("martijn.config.workarounds")
require("martijn.plugins")
