package.path = "/home/marc/nvim-plugins/util.nvim/lua/util.lua" .. package.path

local lom = require("neotest.lib.xml")
local util = require("util")
local TestStatus = require("java_test.test-status")
local ResultLine = require("java_test.result-line")
local LineType = require("java_test.line-type")

local M = {}

---@param path string
---@return ResultLine[]
M.parseResults = function(path)
	-- vim.notify(path)
	-- local fullPath = vim.fn.getcwd() .. "/" .. path
	-- print(fullPath)

	local files = vim.fn.glob(path .. "*.xml"):split("\n")

	local lines = {} ---@type ResultLine[]

	for _, filePath in ipairs(files) do
		local testReport = lom.parse(table.concat(vim.fn.readfile(filePath), ""))
		local file = filePath:removePrefix(path .. "TEST-"):removeSuffix(".xml")
		local classStartIndex = string.find(file, "[A-Z]")

		file = file:sub(classStartIndex)

		local fileContainsErrors = false
		local testCases = testReport.testsuite.testcase
		for _, testCase in ipairs(testCases) do
			local failure = testCase.failure or false
			local error = testCase.error or false
			if failure or error then
				fileContainsErrors = true
			end
		end

		table.insert(lines, ResultLine.new(LineType.Package, file, fileContainsErrors and TestStatus.Failed or TestStatus.Passed))

		if #testCases == 0 then
			testCases = { testCases }
		end
		for _, testCase in ipairs(testCases) do
			-- vim.notify(util.table_to_string(testCase))
			local failure = testCase.failure
			local error = testCase.error
			if failure == nil and error == nil then
				table.insert(lines, ResultLine.new(LineType.TestCase, testCase._attr.name, TestStatus.Passed))
			else
				local message = {}
				if failure ~= nil then
					message = testCase.failure
				else
					if error ~= nil then
						message = testCase.error
					end
				end

				-- for k, v in ipairs(message) do
				-- 	vim.notify(k .. " " .. v)
				-- end
				-- vim.notify("Setting message: " .. message[1])
				table.insert(lines, ResultLine.new(LineType.TestCase, testCase._attr.name, TestStatus.Failed, message[1]))
			end
		end
	end

	return lines
end

return M
