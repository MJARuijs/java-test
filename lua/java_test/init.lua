package.path = "/home/marc/nvim-plugins/util.nvim/lua/util.lua" .. package.path

-- local window = require("java_test.windows.windows")
local resultParser = require("java_test.result-parser")
local watcher = require("java_test.file-watcher")
local nui = require("java_test.nuitest")

local config = {}

local M = {}

local results = {}

---@param user_config Config
M.setup = function(user_config)
	config = user_config
	nui.init()
	nui.setRefreshCallback(function()
		M.load_results()
	end)
end

M.load_results = function()
	local fullPath = "/home/marc/Documents/inOne/Development/heidi/reporting/" .. config.testResultPath
	-- watcher.watch(fullPath, function()
	-- 	vim.schedule(function()
	-- 		results = resultParser.parseResults(fullPath)
	-- 		nui.setContent(results)
	-- 	end)
	-- end)
	results = resultParser.parseResults(fullPath)
	nui.setContent(results)
end

M.show = function()
	if #results == 0 then
		M.load_results()
	end
	nui.toggle()
end

M.setContent = function() end

return M
