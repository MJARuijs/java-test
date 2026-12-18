---@class Config
---@field testResultPath string
---@field automaticallyExpandFailedTestFiles boolean
local defaultConfig = {
	testResultPath = "",
	automaticallyExpandFailedTestFiles = true,
}

local M = {}

M.setup = function(args)
	for k, v in pairs(defaultConfig) do
		if args[k] ~= nil then
			M[k] = args[k]
		else
			M[k] = v
		end
	end
end

return M
