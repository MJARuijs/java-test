---@class LineType
---@field indentation string

---@type { [string] : LineType}
local LineType = {
	Package = { indentation = "" },
	TestCase = { indentation = "    " },
}

return LineType
