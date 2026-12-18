package.path = "/home/marc/nvim-plugins/util.nvim/lua/util.lua" .. package.path

local lom = require("neotest.lib.xml")
local TestStatus = require("java_test.test-status")
local ResultLine = require("java_test.result-line")
local LineType = require("java_test.line-type")
local TestFile = require("java_test.test-file")

local M = {}
local testFiles = {}

---@param fileContent table
---@return ResultLine[]
local parseTestResult = function(fileContent, className)
	local lines = {}
	local fileContainsErrors = false
	local testReport = lom.parse(table.concat(fileContent, ""))
	local testCases = testReport.testsuite.testcase
	for _, testCase in ipairs(testCases) do
		local failure = testCase.failure or false
		local error = testCase.error or false
		if failure or error then
			fileContainsErrors = true
		end
	end

	-- table.insert(lines, ResultLine.new(LineType.Package, className, TestStatus.Passed))
	table.insert(lines, ResultLine.new(LineType.Package, className, fileContainsErrors and TestStatus.Failed or TestStatus.Passed))

	if #testCases == 0 then
		testCases = { testCases }
	end
	for _, testCase in ipairs(testCases) do
		local failure = testCase.failure
		local error = testCase.error
		-- if failure == nil and error == nil then
		table.insert(lines, ResultLine.new(LineType.TestCase, testCase._attr.name, TestStatus.Passed))
		-- else
		-- 	local message = {}
		-- 	if failure ~= nil then
		-- 		message = testCase.failure
		-- 	elseif error ~= nil then
		-- 		message = testCase.error
		-- 	end
		--
		-- 	-- if className == "OrderAggregateResourceTest" then
		-- 	-- 	vim.notify("EDGE CASE")
		-- 	--
		-- 	-- 	local _, secondFileContent = pcall(
		-- 	-- 		vim.fn.readfile,
		-- 	-- 		"/home/marc/Documents/inOne/Development/heidi/reporting/target/surefire-reports/nl.inone.reporting.boundary.OrderAggregateResourceTest.txt"
		-- 	-- 	)
		-- 	--
		-- 	-- 	local testMessage = ""
		-- 	-- 	local startOfMessageFound = false
		-- 	-- 	for _, l in ipairs(secondFileContent) do
		-- 	-- 		if startOfMessageFound then
		-- 	-- 			vim.notify("Line length: " .. l:len() .. ". Line: " .. l)
		-- 	-- 			if l:len() == 0 then
		-- 	-- 				break
		-- 	-- 			end
		-- 	-- 			testMessage = testMessage .. l .. "\n"
		-- 	-- 		end
		-- 	--
		-- 	-- 		if l:find(testCase._attr.name) ~= nil and l:trim():endsWith("FAILURE!") then
		-- 	-- 			startOfMessageFound = true
		-- 	-- 		end
		-- 	-- 	end
		-- 	-- 	vim.notify("Setting message: " .. testMessage)
		-- 	-- 	table.insert(lines, ResultLine.new(LineType.TestCase, testCase._attr.name, TestStatus.Failed, nil, testMessage))
		-- 	-- else
		-- 	table.insert(lines, ResultLine.new(LineType.TestCase, testCase._attr.name, TestStatus.Failed, nil))
		-- 	-- end
		-- end
	end
	return lines
end

local parseResult = function(basePath, fileContent, filePath)
	local lines = {}

	local className = filePath:removePrefix(basePath .. "TEST-"):removeSuffix(".xml")
	local classStartIndex = string.find(className, ".[^.]*$") + 1
	className = string.sub(className, classStartIndex)
	-- className = test

	-- className = className:sub(classStartIndex)
	-- vim.notify("TEST: " .. test)
	-- vim.notify("className: " .. className)
	-- vim.notify("filePath: " .. filePath)
	-- vim.notify("basePath: " .. basePath)
	vim.notify("Calling parseTestResult for " .. className)
	return parseTestResult(fileContent, className)

	-- local fileContainsErrors = false
	-- local testReport = lom.parse(table.concat(fileContent, ""))
	-- local testCases = testReport.testsuite.testcase
	-- for _, testCase in ipairs(testCases) do
	-- 	local failure = testCase.failure or false
	-- 	local error = testCase.error or false
	-- 	if failure or error then
	-- 		fileContainsErrors = true
	-- 	end
	-- end
	--
	-- table.insert(lines, ResultLine.new(LineType.Package, className, fileContainsErrors and TestStatus.Failed or TestStatus.Passed))
	--
	-- if #testCases == 0 then
	-- 	testCases = { testCases }
	-- end
	-- for _, testCase in ipairs(testCases) do
	-- 	local failure = testCase.failure
	-- 	local error = testCase.error
	-- 	if failure == nil and error == nil then
	-- 		vim.notify("No error for " .. testCase._attr.name)
	-- 		table.insert(lines, ResultLine.new(LineType.TestCase, testCase._attr.name, TestStatus.Passed))
	-- 	else
	-- 		local message = {}
	-- 		if failure ~= nil then
	-- 			vim.notify("Settnig message to " .. testCase.failure)
	-- 			message = testCase.failure
	-- 		else
	-- 			if error ~= nil then
	-- 				vim.notify("Settnig message to " .. testCase.error)
	-- 				message = testCase.error
	-- 			end
	-- 		end
	--
	-- 		table.insert(lines, ResultLine.new(LineType.TestCase, testCase._attr.name, TestStatus.Failed, nil, message[1]))
	-- 	end
	-- end
	-- return lines
end

---@param basePath string
---@return ResultLine[]
M.parseResults = function(basePath)
	local files = vim.fn.glob(basePath .. "*.xml"):split("\n")
	local lines = {} ---@type ResultLine[]

	for _, filePath in ipairs(files) do
		local status, fileContent = pcall(vim.fn.readfile, filePath)

		if not status then
			vim.notify("Caught error: " .. fileContent)
		else
			vim.notify("Calling parseResult for " .. filePath)
			local resultLines = parseResult(basePath, fileContent, filePath)
			for _, resultLine in ipairs(resultLines) do
				table.insert(lines, resultLine)
			end
		end
	end
	return lines
end

---@param fullName_or_displayName string
---@return ResultLine[]
M.parseTestResults = function(basePath, fullName_or_displayName)
	local testFileToParse = nil
	for _, testFile in ipairs(testFiles) do
		if testFile.fullName == fullName_or_displayName or testFile.displayName == fullName_or_displayName then
			testFileToParse = testFile
			break
		end
	end

	if testFileToParse == nil then
		return {}
	end

	local status, fileContent = pcall(vim.fn.readfile, basePath .. "TEST-" .. testFileToParse.fullName .. ".xml")
	local lines = {}
	if not status then
		vim.notify("Caught error: " .. fileContent)
	else
		local resultLines = parseTestResult(fileContent, testFileToParse.fileName)
		for _, resultLine in ipairs(resultLines) do
			table.insert(lines, resultLine)
		end
	end
	return lines
end

---@return TestFile[]
M.prepareResults = function()
	testFiles = {}
	local files = vim.fs.find(function(name, path)
		return name:match(".*Test[s]?%.java") and path:match("src/test/*/")
	end, { limit = math.huge, type = "file" })

	for _, testClass in ipairs(files) do
		local fullName =
			testClass:removePrefix(vim.fn.getcwd() .. "/src/test/"):removePrefix("java/"):removePrefix("kotlin/"):removeSuffix(".java"):gsub("%/", ".")
		local classStartIndex = string.find(testClass, "/[^/]*$") + 1

		local testFileName = testClass:sub(classStartIndex):removeSuffix(".java")
		local displayName = nil
		local fileLines = vim.fn.readfile(testClass)

		local classDefinitionLineNumber = -1
		for i, line in ipairs(fileLines) do
			if string.match(line, "[public,private]?class%s") then
				classDefinitionLineNumber = i
				break
			end
		end

		for i = 1, classDefinitionLineNumber do
			local line = fileLines[i]
			displayName = string.match(line, '^%@DisplayName%(%"(.*)%"%)')
			if displayName ~= nil then
				break
			end
		end

		if displayName == nil then
			displayName = ""
		end

		table.insert(testFiles, TestFile.new(testFileName, fullName, testClass, displayName))
	end

	return testFiles
end

return M
