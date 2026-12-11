local TestStatus = require("java_test.test-status")
local LineType = require("java_test.line-type")
local Layout = require("nui.layout")
local Split = require("nui.split")
local Tree = require("nui.tree")
local Line = require("nui.line")

local tree = nil

local M = {}

M.refreshCallback = function() end

M.setRefreshCallback = function(callback)
	M.refreshCallback = callback
end

local vertical_split = Split({
	win_options = {
		relativenumber = false,
		number = false,
		signcolumn = "no",
	},
})
local horizontal_split = Split({
	win_options = {
		relativenumber = false,
		number = false,
		signcolumn = "no",
	},
})

local layout = Layout(
	{
		position = "bottom",
		size = {
			height = "50%",
		},
	},
	Layout.Box({
		Layout.Box(vertical_split, { size = "30%" }),
		Layout.Box(horizontal_split, { size = "70%" }),
	})
)

local is_visible = false

---@param resultLine ResultLine
local function createNode(resultLine)
	return Tree.Node({
		resultLine = resultLine,
	})
end

M.render = function()
	if tree == nil then
		return
	end
	tree:render()
end

M.toggle = function()
	if is_visible then
		M.hide()
	else
		M.show()
		M.render()
	end
end

M.mount = function()
	layout:mount()
end

M.unmount = function()
	layout:unmount()
end

M.show = function()
	layout:show()
	for _, status in pairs(TestStatus) do
		vim.fn.matchadd(status.highlight, status.icon)
	end

	is_visible = true

	-- vim.bo[vertical_split.bufnr].modifiable = false
	-- vim.bo[vertical_split.bufnr].readonly = true
	vim.bo[vertical_split.bufnr].buflisted = false

	-- vim.bo[horizontal_split.bufnr].modifiable = false
	-- vim.bo[horizontal_split.bufnr].readonly = true
	vim.bo[horizontal_split.bufnr].buflisted = false
	vim.api.nvim_set_current_win(vertical_split.winid)
end

M.hide = function()
	layout:hide()
	is_visible = false
end

M.init = function()
	vertical_split:map("n", { "<enter>", "l" }, function()
		local node = tree:get_node()

		if node == nil then
			return
		end

		if node:is_expanded() then
			node:collapse()
		else
			node:expand()
		end

		tree:render()
	end)

	vertical_split:map("n", "h", function()
		local node = tree:get_node()

		if node == nil then
			return
		end

		node:collapse()

		tree:render()
	end)

	local previousLine = 1

	vertical_split:map("n", "r", function()
		M.refreshCallback()
	end)

	vertical_split:map("n", "e", function()
		for _, node in ipairs(tree:get_nodes()) do
			if not node:is_expanded() then
				node:expand()
			end
		end
		tree:render()
	end)

	vertical_split:map("n", "c", function()
		for _, node in ipairs(tree:get_nodes()) do
			if node:has_children() and node:is_expanded() then
				node:collapse()
			end
		end
		tree:render()
	end)

	vertical_split:on("CursorMoved", function()
		local currentLine = vim.api.nvim_win_get_cursor(vertical_split.winid)[1]
		if previousLine == currentLine then
			return
		end
		previousLine = currentLine

		local node = tree:get_node()

		if node == nil then
			return
		end

		if node.resultLine.message ~= nil then
			vim.api.nvim_buf_set_lines(horizontal_split.bufnr, 0, 0, false, node.resultLine.message:split("\t"))
		else
			vim.api.nvim_buf_set_lines(horizontal_split.bufnr, 0, vim.api.nvim_buf_line_count(horizontal_split.bufnr), false, {})
		end
	end)
end

---@param content ResultLine[]
M.setContent = function(content)
	if tree == nil then
		tree = Tree({
			bufnr = vertical_split.bufnr,
			prepare_node = function(node)
				local resultLine = node.resultLine
				local line = Line()
				line:append(resultLine.type.indentation)
				line:append(resultLine.type == LineType.Package and node:is_expanded() and " " or resultLine.type == LineType.Package and " " or "")
				line:append(resultLine.testStatus.icon, resultLine.testStatus ~= nil and resultLine.testStatus.highlight or "")
				line:append(resultLine.text)

				return line
			end,
		})

		local packageNodeId = ""

		for _, node in ipairs(tree:get_nodes()) do
			tree:remove_node(node._id)
		end

		for _, line in ipairs(content) do
			local isPackageLine = line.type == LineType.Package

			if isPackageLine then
				local packageNode = createNode(line)
				tree:add_node(packageNode)
				packageNodeId = packageNode._id
			else
				local node = createNode(line)
				tree:add_node(node, packageNodeId)
			end
		end
	else
		vim.notify("RELOADING")
		for _, newContent in ipairs(content) do
			for _, node in ipairs(tree:get_nodes()) do
				-- tree:

				-- vim.notify(node._id .. " " .. node.resultLine.text)
			end
		end
	end
	-- vim.bo[vertical_split.bufnr].modifiable = true
	-- vim.bo[vertical_split.bufnr].readonly = false
	-- vim.api.nvim_buf_set_lines(vertical_split.bufnr, 0, vim.api.nvim_buf_line_count(vertical_split.bufnr), false, {})
end

return M
