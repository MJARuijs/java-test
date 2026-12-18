local TestStatus = require("java_test.test-status")
local LineType = require("java_test.line-type")
local Layout = require("nui.layout")
local Split = require("nui.split")
local Tree = require("nui.tree")
local Line = require("nui.line")
local config = require("java_test.config")
local ResultLine = require("java_test.result-line")
local spinner = require("spinner")

local tree = nil
local is_visible = false
local most_recent_window = -1

local M = {}

local root_nodes = {}

M.refreshCallback = function() end

M.setMostRecentWindow = function(win)
	most_recent_window = win
end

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
		relative = "editor",
		size = {
			height = "40%",
		},
	},
	Layout.Box({
		Layout.Box(vertical_split, { size = "30%" }),
		Layout.Box(horizontal_split, { size = "70%" }),
	})
)

local function setKeyMaps()
	vertical_split:map("n", { "<enter>", "l" }, function()
		if tree == nil then
			return
		end

		local node = tree:get_node()

		if node == nil then
			vim.notify("Node is nil")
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
		if tree == nil then
			return
		end

		local node = tree:get_node()

		if node == nil then
			return
		end

		node:collapse()

		tree:render()
	end)

	vertical_split:map("n", "r", function()
		M.refreshCallback()
	end)

	vertical_split:map("n", "e", function()
		if tree == nil then
			return
		end

		for _, node in ipairs(tree:get_nodes()) do
			if not node:is_expanded() then
				node:expand()
				tree:render()
			end
		end
		tree:render()
	end)

	vertical_split:map("n", "c", function()
		if tree == nil then
			return
		end

		for _, node in ipairs(tree:get_nodes()) do
			if node:has_children() and node:is_expanded() then
				node:collapse()
				tree:render()
			end
		end
		tree:render()
	end)

	vertical_split:map("n", "gd", function()
		if tree == nil then
			vim.notify("Tree is nil..")
			return
		end

		local node = tree:get_node(2)
		if node == nil then
			vim.notify("Node is nil..")
			return
		end

		if node.resultLine.type == LineType.Package then
			local files = vim.fs.find(function(name, path)
				return name:match(node.resultLine.text .. ".java") and path:match("src/test/*/")
			end, { limit = 1, type = "file" })

			for _, file in ipairs(files) do
				vim.notify("Opening file: " .. file)

				vim.api.nvim_set_current_win(most_recent_window)
				-- vim.api.nvim_list_wins
				vim.cmd("e " .. file)
			end
		end
	end)

	local most_recent_window_backup = -1

	-- vim.api.nvim_create_autocmd("WinLeave", {
	-- 	callback = function()
	-- 		most_recent_window_backup = most_recent_window
	-- 		most_recent_window = vim.api.nvim_get_current_win()
	-- 		-- local buf = vim.api.nvim_win_get_buf(most_recent_window)
	-- 		-- local name = vim.api.nvim_buf_get_name(buf)
	-- 		-- vim.notify("Most recent window: " .. most_recent_window .. ": " .. name)
	-- 	end,
	-- })
	--
	-- vim.api.nvim_create_autocmd("WinEnter", {
	-- 	callback = function()
	-- 		local currentWindow = vim.api.nvim_get_current_win()
	-- 		if currentWindow == horizontal_split.winid then
	-- 			most_recent_window = most_recent_window_backup
	-- 		end
	-- 		-- local buf = vim.api.nvim_win_get_buf(most_recent_window)
	-- 		-- local name = vim.api.nvim_buf_get_name(buf)
	-- 		-- vim.notify("Most recent window: " .. most_recent_window .. ": " .. name)
	-- 	end,
	-- })

	local previousLine = 1

	vertical_split:on("CursorMoved", function()
		if tree == nil then
			return
		end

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
			vim.api.nvim_buf_set_lines(horizontal_split.bufnr, 0, vim.api.nvim_buf_line_count(horizontal_split.bufnr), false, {})
			vim.api.nvim_buf_set_lines(horizontal_split.bufnr, 0, 0, false, node.resultLine.message:split("\n"))
		else
			vim.api.nvim_buf_set_lines(horizontal_split.bufnr, 0, vim.api.nvim_buf_line_count(horizontal_split.bufnr), false, {})
		end
	end)
end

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

M.isVisible = function()
	return is_visible
end

M.toggle = function()
	if is_visible then
		M.hide()
	else
		M.show()
		M.render()
	end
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
	tree = Tree({
		bufnr = vertical_split.bufnr,

		prepare_node = function(node)
			local resultLine = node.resultLine
			local line = Line()

			if resultLine == nil then
				vim.notify("Got nil resultLine for node " .. node._id, vim.log.levels.ERROR)
				return
			end
			line:append(resultLine.type.indentation)

			if resultLine.testStatus ~= nil then
				line:append(resultLine.type == LineType.Package and node:is_expanded() and " " or resultLine.type == LineType.Package and " " or "")
				line:append(resultLine.testStatus.icon, resultLine.testStatus ~= nil and resultLine.testStatus.highlight or "")
			end

			line:append(resultLine.text)

			-- node._id = resultLine.text

			return line
		end,
	})

	setKeyMaps()
end

local function clear()
	tree = Tree({
		bufnr = vertical_split.bufnr,

		prepare_node = function(node)
			local resultLine = node.resultLine
			local line = Line()

			line:append(resultLine.type.indentation)

			if resultLine.testStatus ~= nil then
				line:append(resultLine.type == LineType.Package and node:is_expanded() and " " or resultLine.type == LineType.Package and " " or "")
				line:append(resultLine.testStatus.icon, resultLine.testStatus ~= nil and resultLine.testStatus.highlight or "")
			end

			line:append(resultLine.text)

			-- node._id = resultLine.text

			return line
		end,
	})
end

local findNode = function(id)
	if tree == nil then
		return
	end

	vim.notify("Finding node. Tree size: " .. #tree:get_nodes())
	for _, node in ipairs(tree:get_nodes()) do
		if node.resultLine.text == id then
			vim.notify("Found node " .. node.resultLine.text .. " " .. node._id)
			return node
		end
	end
	return nil
end

-- local loaded_content = {}

-- local function checkIfNodeIsLoaded(id)
-- 	for _, v in ipairs(loaded_content) do
-- 		if v == id then
-- 			return true
-- 		end
-- 	end
-- 	return false
-- end

---@param content ResultLine[]
M.setContent = function(content)
	vim.notify("Setting content: " .. #content)

	if tree == nil then
		return
	end

	local packageNodeId = ""
	for _, line in ipairs(content) do
		local node = findNode(line.text)

		-- If the tree root-nodes were already created using prepareRun()
		if node ~= nil then
			-- for _, v in ipairs(tree.nodes.root_ids) do
			-- node = tree:get_node(v)
			-- if node._id == line.text then
			-- node._id = line.text
			node.resultLine = line
			-- spinner.stop("dots_" .. line.text)
			packageNodeId = node._id
			-- table.insert(loaded_content, node._id)
			-- end
			-- end
		else
			node = createNode(line)
			vim.notify("Creating new node: " .. line.text)
			if line.type == LineType.Package then
				-- node._id = line.text
				-- root_nodes[line.text] = node._id
				tree:add_node(node)
				packageNodeId = node._id

				-- local a1 = Tree.Node({ resultLine = ResultLine.new(LineType.TestCase, "a1", TestStatus.Passed, "", "") })
				-- local a1 = Tree.Node({ text = "a1" })
				-- tree:add_node(a1, packageNodeId)
				-- table.insert(loaded_content, node._id)
			else
				-- local parentNodeId = root_nodes[packageNodeId]

				tree:add_node(node, packageNodeId)
				-- for _, v in ipairs(tree.nodes.root_ids) do
				-- 	local parentNode = tree:get_node(v)
				-- 	if parentNode.resultLine.text == packageNodeId then
				-- 		-- node._id = line.text
				-- 		tree:add_node(node, v)
				-- 		-- table.insert(loaded_content, packageNodeId .. "_" .. node._id)
				-- 	end
				-- end
			end
			-- vim.notify("Created node (" .. node.resultLine.text .. ") with message " .. node.resultLine.message)
		end
	end

	if config.automaticallyExpandFailedTestFiles then
		for _, node in ipairs(tree:get_nodes()) do
			if node.resultLine.type == LineType.Package then
				if node.resultLine.testStatus == TestStatus.Failed then
					node:expand()
				end
			end
		end
	end
	--
	tree:render()
end

---@param testFiles TestFile[]
M.prepareRun = function(testFiles)
	-- loaded_content = {}
	-- vim.notify("Preparing run")
	clear()

	if tree == nil then
		return
	end

	local pattern = "dots"
	for i, testClass in ipairs(testFiles) do
		local packageNode = createNode(ResultLine.new(LineType.Package, testClass.fileName, nil, testClass.displayName))
		-- packageNode._id = testClass.fileName:removeSuffix(".java")
		local packageNodeId = testClass.fileName:removeSuffix(".java")

		-- root_nodes[testClass.fileName] = packageNode._id
		-- table.insert(root_nodes, testClass.fileName, packageNode._id)
		-- vim.notify("Creating package node: " .. packageNode._id)
		tree:add_node(packageNode)
		-- local a1 = Tree.Node({ resultLine = ResultLine.new(LineType.TestCase, "a1", TestStatus.Passed, "", "") })

		-- tree:add_node(a1, packageNode._id)

		-- vim.notify("Adding spinner for " .. testClass.fileName .. " at " .. i - 1)
		-- require("spinner").config(pattern .. "_" .. testClass.fileName, {
		-- 	kind = "extmark",
		-- 	bufnr = vertical_split.bufnr,
		-- 	row = i - 1,
		-- 	col = 0,
		-- 	virt_text_pos = "right_align",
		-- 	virt_text_win_col = nil,
		-- 	fmt = function(event)
		-- 		return event.text .. " "
		-- 	end,
		-- })
		-- require("spinner").start(pattern .. "_" .. testClass.fileName)
	end

	tree:render()
	-- vim.api.nvim_buf_set_lines(vertical_split.bufnr, 0, -1, false, testClasses)
end

M.showSpinner = function()
	vim.notify("STARTING TESTS")
	clear()
	local pattern = "dots"

	spinner.config(pattern, {
		kind = "extmark",
		bufnr = vertical_split.bufnr,
		row = 0,
		col = 0,
		fmt = function(event)
			if event.status ~= nil and event.status ~= require("spinner.status").STOPPED then
				return event.text .. " Tests running.."
			end
			return ""
		end,
	})

	spinner.start(pattern)
end

return M
