local M = {}

local overviewWindow = require("java_test.windows.overview-window")
local logWindow = require("java_test.windows.log-window")

M.show = function()
	overviewWindow.show()
	logWindow.show()
end

---@param content string[]
M.setContent = function(content)
	overviewWindow.setContent(content)
end

return M
