---@class ResultLine
---@field type LineType
---@field text string
---@field testStatus? TestStatus
---@field message? string
local ResultLine = {}
ResultLine.__index = ResultLine

---@param type LineType
---@param text string
---@param testStatus? TestStatus
---@param message? string
function ResultLine.new(type, text, testStatus, message)
	return setmetatable({
		type = type,
		text = text,
		testStatus = testStatus,
		message = message,
	}, ResultLine)
end

return ResultLine
