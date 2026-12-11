local M = {}

---@param fileName string
---@param callback fun()
M.watch = function(fileName, callback)
	local fileEvent = vim.loop.new_fs_event()
	vim.loop.fs_event_start(fileEvent, fileName, { recursive = true }, callback)
end

return M
