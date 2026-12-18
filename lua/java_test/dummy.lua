local Layout = require("nui.layout")
local Split = require("nui.split")
local spinner = require("spinner")
local Tree = require("nui.tree")
local Line = require("nui.line")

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

local M = {}

local pattern = "dots"
local tree = nil

local runningSpinners = {}

M.init = function()
	tree = Tree({
		bufnr = vertical_split.bufnr,
		prepare_node = function(node)
			local line = Line()
			line:append(node.text)
			local i = #runningSpinners + 1
			spinner.config(pattern .. "_" .. i, {
				kind = "extmark",
				bufnr = vertical_split.bufnr,
				placeholder = "@",
				row = i - 1,
				col = 1,
				virt_text_pos = "overlay",
				virt_text_win_col = 40,
			})
			vim.notify("Starting spinner: " .. pattern .. "_" .. i .. " " .. node.text .. " " .. #tree:get_nodes())
			spinner.start(pattern .. "_" .. i)
			table.insert(runningSpinners, i)
			return line
		end,
	})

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
	vertical_split:map("n", { "<enter>", "l" }, function()
		if tree == nil then
			return
		end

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
end

M.trigger = function()
	vim.notify("Trigger!")
	for i = 1, 4 do
		spinner.stop(pattern .. "_" .. i)
	end
end

local function clear()
	if tree == nil then
		return
	end

	for _, v in ipairs(tree.nodes.root_ids) do
		tree:remove_node(v)
	end
	tree:render()
	vim.bo[vertical_split.bufnr].modifiable = true
	vim.bo[vertical_split.bufnr].readonly = false
	vim.api.nvim_buf_set_lines(vertical_split.bufnr, 0, -1, false, {})
end

local aId = ""
local bId = ""
M.prepare = function()
	if tree == nil then
		return
	end

	clear()
	local a = Tree.Node({ text = "a" })
	local b = Tree.Node({ text = "b" })

	tree:add_node(a)
	tree:add_node(b)
	-- a._id = "a"
	-- b._id = "b"
	aId = a._id
	bId = b._id
	-- local a1 = Tree.Node({ text = "a1" })
	-- local a2 = Tree.Node({ text = "a2" })
	-- local b = Tree.Node({ text = "b" })
	-- local b1 = Tree.Node({ text = "b1" })
	-- local b2 = Tree.Node({ text = "b2" })

	local aId = ""
	-- for _, v in ipairs(tree.nodes.root_ids) do
	--   local node = tree:get_node(v)
	--   if node.id == "a" then
	--     aId =
	--   end
	-- end
	-- tree:add_node(a)
	-- tree:add_node(a1, a._id)
	-- tree:add_node(a2, a._id)
	-- tree:add_node(b)
	-- tree:add_node(b1, b._id)
	-- tree:add_node(b2, b._id)

	-- tree:add_node(a1, "a")
	-- tree:add_node(a2, "a")
	-- tree:add_node(b1, "b")
	-- tree:add_node(b2, "b")
end

M.setContent = function()
	if tree == nil then
		return
	end

	-- local a = Tree.Node({ text = "a" })
	local a1 = Tree.Node({ text = "a1" })
	local a2 = Tree.Node({ text = "a2" })
	-- local b = Tree.Node({ text = "b" })
	local b1 = Tree.Node({ text = "b1" })
	local b2 = Tree.Node({ text = "b2" })

	-- local aId = ""
	-- for _, v in ipairs(tree.nodes.root_ids) do
	--   local node = tree:get_node(v)
	--   if node.id == "a" then
	--     aId =
	--   end
	-- end
	-- tree:add_node(a)
	-- tree:add_node(a1, a._id)
	-- tree:add_node(a2, a._id)
	-- tree:add_node(b)
	-- tree:add_node(b1, b._id)
	-- tree:add_node(b2, b._id)

	tree:add_node(a1, aId)
	tree:add_node(a2, aId)
	tree:add_node(b1, bId)
	tree:add_node(b2, bId)
	tree:render()
end

-- if tree == nil then
-- 	return
-- end
--
-- clear()
--
-- local a = Tree.Node({ text = "a" })
-- local a1 = Tree.Node({ text = "a1" })
-- local a2 = Tree.Node({ text = "a2" })
-- local b = Tree.Node({ text = "b" })
-- local b1 = Tree.Node({ text = "b1" })
-- local b2 = Tree.Node({ text = "b2" })
-- tree:add_node(a)
-- tree:add_node(a1, a._id)
-- tree:add_node(a2, a._id)
-- tree:add_node(b)
-- tree:add_node(b1, b._id)
-- tree:add_node(b2, b._id)
--
-- tree:render()
-- layout:show()
M.show = function()
	if tree == nil then
		return
	end

	-- clear()
	--
	-- local a = Tree.Node({ text = "a" })
	-- local a1 = Tree.Node({ text = "a1" })
	-- local a2 = Tree.Node({ text = "a2" })
	-- local b = Tree.Node({ text = "b" })
	-- local b1 = Tree.Node({ text = "b1" })
	-- local b2 = Tree.Node({ text = "b2" })
	-- tree:add_node(a)
	-- tree:add_node(a1, a._id)
	-- tree:add_node(a2, a._id)
	-- tree:add_node(b)
	-- tree:add_node(b1, b._id)
	-- tree:add_node(b2, b._id)
	tree:render()
	layout:show()
end

return M
