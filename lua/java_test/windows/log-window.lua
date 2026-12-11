local M = {}

local buffer = nil

M.show = function()
	if buffer == nil then
		buffer = vim.api.nvim_create_buf(false, false)
		vim.bo[buffer].modifiable = false
		vim.bo[buffer].readonly = true
		vim.bo[buffer].buflisted = false
	end

	vim.api.nvim_open_win(buffer, true, {
		split = "right",
		width = 250,
	})

	local window = vim.api.nvim_get_current_win()
	vim.wo[window].relativenumber = false
	vim.wo[window].number = false
	vim.wo[window].signcolumn = "no"
end

return M
