-- Clipboard integration for vis (Wayland/X11/vis-clipboard)
local M = {}

local function command_exists(cmd)
	local f = io.popen('command -v ' .. cmd .. ' 2>/dev/null')
	if not f then return false end
	local out = f:read('*a') or ''
	f:close()
	return out:match('%S') ~= nil
end

local function detect_backend()
	-- Prefer explicit Wayland/X11 tools, fallback to vis-clipboard
	local wayland = os.getenv('WAYLAND_DISPLAY')
	local x11 = os.getenv('DISPLAY')
	if wayland and wayland ~= '' then
		if command_exists('wl-copy') and command_exists('wl-paste') then
			return 'wl-clipboard'
		end
	end
	if x11 and x11 ~= '' then
		if command_exists('xclip') then return 'xclip' end
		if command_exists('xsel') then return 'xsel' end
	end
	-- Fallbacks (vis-clipboard auto-detects; also works if env vars odd)
	if command_exists('vis-clipboard') then
		-- verify it's usable
		local ok = os.execute('vis-clipboard --usable >/dev/null 2>&1')
		if ok == true or ok == 0 then return 'vis-clipboard' end
	end
	if command_exists('wl-copy') and command_exists('wl-paste') then return 'wl-clipboard' end
	if command_exists('xclip') then return 'xclip' end
	if command_exists('xsel') then return 'xsel' end
	return nil
end

local function copy_cmd()
	local b = detect_backend()
	if b == 'wl-clipboard' then return 'wl-copy' end
	if b == 'xclip' then return 'xclip -selection clipboard -in' end
	if b == 'xsel' then return 'xsel --clipboard --input' end
	if b == 'vis-clipboard' then return 'vis-clipboard --copy' end
	return nil
end

local function paste_cmd()
	local b = detect_backend()
	if b == 'wl-clipboard' then return 'wl-paste --no-newline' end
	if b == 'xclip' then return 'xclip -selection clipboard -out' end
	if b == 'xsel' then return 'xsel --clipboard --output' end
	if b == 'vis-clipboard' then return 'vis-clipboard --paste' end
	return nil
end

local function get_selection_text()
	local win = vis.win
	if not win then return nil, 'no window' end
	local file = win.file
	local sel = win.selection
	if not sel or not sel.range then return nil, 'no selection' end
	local r = sel.range
	if not r or r.start == r.finish then
		-- no active range: copy current line
		local line = sel.line
		if not line then return nil, 'no selection' end
		local lrange = file.lines[line]
		if not lrange then return nil, 'no line' end
		return file:content(lrange), nil
	end
	return file:content(r), nil
end

local function write_to_clipboard(text)
	local cmd = copy_cmd()
	if not cmd then return false, 'no clipboard utility found (need wl-copy/wl-paste, xclip, xsel, or vis-clipboard)' end
	local p = io.popen(cmd, 'w')
	if not p then return false, 'failed to run clipboard command' end
	p:write(text or '')
	local ok = p:close()
	if ok == true or ok == 0 then return true, nil end
	return false, 'clipboard command failed'
end

local function read_from_clipboard()
	local cmd = paste_cmd()
	if not cmd then return nil, 'no clipboard utility found (need wl-copy/wl-paste, xclip, xsel, or vis-clipboard)' end
	local p = io.popen(cmd .. ' 2>/dev/null')
	if not p then return nil, 'failed to run clipboard command' end
	local out = p:read('*a')
	local ok = p:close()
	if (ok == true or ok == 0) and out ~= nil then return out, nil end
	-- Some clipboard tools exit non-zero when empty; treat empty as empty.
	if out ~= nil and out ~= '' then return out, nil end
	return '', nil
end

function M.copy()
	local text, err = get_selection_text()
	if not text then
		vis:info('ClipboardCopy: ' .. (err or 'nothing to copy'))
		return
	end
	local ok, cerr = write_to_clipboard(text)
	if ok then
		local n = #text
		vis:info(string.format('ClipboardCopy: %d byte%s', n, n == 1 and '' or 's'))
	else
		vis:info('ClipboardCopy: ' .. (cerr or 'failed'))
	end
end

function M.paste()
	local text, err = read_from_clipboard()
	if not text then
		vis:info('ClipboardPaste: ' .. (err or 'failed'))
		return
	end
	if text == '' then
		vis:info('ClipboardPaste: clipboard empty')
		return
	end
	local win = vis.win
	local file = win and win.file
	local sel = win and win.selection
	if not file or not sel then return end
	local pos = sel.pos or 0
	-- If there is a selection, replace it; otherwise insert at cursor.
	local r = sel.range
	if r and r.start ~= r.finish then
		file:delete(r)
		file:insert(r.start, text)
		sel.pos = r.start + #text
	else
		file:insert(pos, text)
		sel.pos = pos + #text
	end
	vis:info('ClipboardPaste: pasted')
end

function M.setup()
	if not vis.command_register then
		vis:info('clipboard.lua: vis:command_register not available')
		return
	end
	vis:command_register('ClipboardCopy', function() M.copy() end, 'Copy selection/line to system clipboard')
	vis:command_register('ClipboardPaste', function() M.paste() end, 'Paste from system clipboard')
end

return M
