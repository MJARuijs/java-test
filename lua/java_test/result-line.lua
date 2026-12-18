---@class ResultLine
---@field type LineType
---@field text string
---@field testStatus? TestStatus
---@field displayName? string
---@field message? string
local ResultLine = {}
ResultLine.__index = ResultLine

---@param type LineType
---@param text string
---@param testStatus? TestStatus
---@param displayName? string
---@param message? string
function ResultLine.new(type, text, testStatus, displayName, message)
	return setmetatable({
		type = type,
		text = text,
		testStatus = testStatus,
		displayName = displayName,
		message = message,
	}, ResultLine)
end

return ResultLine
