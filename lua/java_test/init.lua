package.path = "/home/marc/nvim-plugins/util.nvim/lua/util.lua" .. package.path

local resultParser = require("java_test.result-parser")
local nui = require("java_test.nuitest")
local config = require("java_test.config")
local dummy = require("java_test.dummy")

local M = {}

local results = {}

---@param user_config Config
M.setup = function(user_config)
	config.setup(user_config)

	nui.init()
	nui.setRefreshCallback(function()
		nui.clear()
		M.load_results()
	end)
end

M.prepare_results = function()
	local testClasses = resultParser.prepareResults()
	nui.prepareRun(testClasses)
end

M.load_results = function()
	local fullPath = vim.fn.getcwd() .. "/" .. config.testResultPath
	results = resultParser.parseResults(fullPath)
	nui.setContent(results)
end

M.load_test_results = function(fullName_or_displayName)
	vim.notify("Loading test results " .. fullName_or_displayName)
	local fullPath = vim.fn.getcwd() .. "/" .. config.testResultPath
	results = resultParser.parseTestResults(fullPath, fullName_or_displayName)
	nui.setContent(results)
end

M.show_spinner = function()
	nui.showSpinner()
end

M.show = function()
	nui.show()
end

-- local most_recent_window = -1

M.toggle = function()
	-- nui.setMostRecentWindow(vim.api.nvim_get_current_win())
	-- most_recent_window = vim.api.nvim_get_current_win()
	nui.toggle()
	if nui.isVisible() then
		-- local buf = vim.api.nvim_win_get_buf(most_recent_window)
		-- local name = vim.api.nvim_buf_get_name(buf)
		-- vim.notify("Most recent window: " .. most_recent_window .. ": " .. name)
		if nui.size() == 0 then
			M.load_results()
		end
	end
end

M.test = function()
	dummy.init()
	dummy.prepare()
	dummy.setContent()
	dummy.show()
	-- vim.defer_fn(function()
	-- 	dummy.setContent()
	-- end, 3000)
	-- vim.defer_fn(dummy.trigger, 3000)
end

M.setContent = function() end

return M
