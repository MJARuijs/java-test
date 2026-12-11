local TestStatus = require("java_test.test-status")

local M = {}

local buffer = -1
local window = -1

local function create()
	buffer = vim.api.nvim_create_buf(false, false)
end

M.show = function()
	if buffer == -1 then
		create()
	end

	vim.api.nvim_open_win(buffer, true, {
		split = "below",
		height = 25,
	})

	window = vim.api.nvim_get_current_win()
	vim.wo[window].relativenumber = false
	vim.wo[window].number = false
	vim.wo[window].signcolumn = "no"
end

---@param content string[]
M.setContent = function(content)
	vim.api.nvim_buf_set_lines(buffer, 0, 0, false, content)
	-- vim.bo[buffer].readonly = true
	-- vim.bo[buffer].modifiable = false
	vim.bo[buffer].buflisted = false
	vim.api.nvim_set_current_win(window)
	for _, status in pairs(TestStatus) do
		vim.fn.matchadd(status.highlight, status.icon)
	end
end

return M
