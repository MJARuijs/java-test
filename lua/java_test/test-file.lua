---@class TestFile
---@field fileName string
---@field fullName string
---@field path? string
---@field displayName? string
local TestFile = {}
TestFile.__index = TestFile

---@param fileName string
---@param fullName string
---@param path? string
---@param displayName? string
function TestFile.new(fileName, fullName, path, displayName)
	return setmetatable({
		fileName = fileName,
		fullName = fullName,
		path = path,
		displayName = displayName,
	}, TestFile)
end

return TestFile
