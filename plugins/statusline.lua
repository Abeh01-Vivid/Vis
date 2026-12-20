-- Custom statusline for vis (Tokyo Night friendly)
local M = {}

local modes = {
	[vis.modes.NORMAL] = 'NORMAL',
	[vis.modes.OPERATOR_PENDING] = 'OP-PENDING',
	[vis.modes.VISUAL] = 'VISUAL',
	[vis.modes.VISUAL_LINE] = 'VISUAL-LINE',
	[vis.modes.INSERT] = 'INSERT',
	[vis.modes.REPLACE] = 'REPLACE',
}

local function basename(path)
	if not path or path == '' then return '[No Name]' end
	return path:match('([^/]+)$') or path
end

local function filetype(win)
	local ft = win.syntax
	if not ft or ft == '' then return '-' end
	return ft
end

function M.setup()
	vis.events.subscribe(vis.events.WIN_STATUS, function(win)
		if not win then return end
		local file = win.file
		local sel = win.selection
		local left = {}
		local right = {}

		local name = basename(file and file.name)
		local mod = (file and file.modified) and ' [+]' or ''
		local ro = (file and file.readonly) and ' [RO]' or ''
		table.insert(left, name .. mod .. ro)
		table.insert(left, filetype(win))

		local mode = modes[vis.mode]
		if mode and win == vis.win then
			table.insert(right, mode)
		end

		if sel then
			local line = sel.line or 1
			local col = sel.col or 1
			local pct = ''
			if file and file.size and file.size > 0 and sel.pos then
				pct = string.format(' %d%%', math.floor((sel.pos / file.size) * 100))
			end
			table.insert(right, string.format('Ln %d, Col %d%s', line, col, pct))
		end

		local l = ' ' .. table.concat(left, ' │ ') .. ' '
		local r = ' ' .. table.concat(right, ' │ ') .. ' '
		win:status(l, r)
		return true -- prevent default status handler
	end, 1)
end

return M
