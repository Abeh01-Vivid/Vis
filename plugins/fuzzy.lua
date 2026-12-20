-- Fuzzy file finder for vis (fzf + ripgrep)
local M = {}

local function command_exists(cmd)
	local f = io.popen('command -v ' .. cmd .. ' 2>/dev/null')
	if not f then return false end
	local out = f:read('*a') or ''
	f:close()
	return out:match('%S') ~= nil
end

local function shell_quote(s)
	return "'" .. tostring(s):gsub("'", "'\\''") .. "'"
end

local function project_dir()
	local file = vis.win and vis.win.file
	local path = file and file.path or nil
	if path and path ~= '' then
		local dir = path:match('^(.*)/[^/]+$')
		if dir and dir ~= '' then return dir end
	end
	return os.getenv('PWD') or '.'
end

local function picker_command(dir)
	local base = 'cd ' .. shell_quote(dir) .. ' && '
	-- Prefer rg (respects .gitignore), fallback to git ls-files, then find.
	if command_exists('rg') then
		return base .. "rg --files --hidden --glob '!.git' 2>/dev/null | fzf --prompt='Files> ' --height=100% --reverse"
	end
	-- git ls-files works when inside a repo
	local gitcheck = io.popen(base .. 'git rev-parse --is-inside-work-tree 2>/dev/null')
	local inside = gitcheck and (gitcheck:read('*a') or '') or ''
	if gitcheck then gitcheck:close() end
	if inside:match('true') then
		return base .. "git ls-files -co --exclude-standard 2>/dev/null | fzf --prompt='Files> ' --height=100% --reverse"
	end
	return base .. "find . -type f -not -path '*/.git/*' 2>/dev/null | sed 's#^\\./##' | fzf --prompt='Files> ' --height=100% --reverse"
end

local function open_path(path)
	if not path or path == '' then return end
	-- strip trailing newlines
	path = path:gsub('[\r\n]+$', '')
	if path == '' then return end
	local dir = project_dir()
	local full = path
	if not path:match('^/') then
		full = dir .. '/' .. path
	end
	-- Use vis:command with quoted filename; escape backslashes and quotes
	local cmd = string.format('e %s', shell_quote(full))
	local ok, err = pcall(function() vis:command(cmd) end)
	if not ok then
		-- fallback: try open
		local ok2 = pcall(function() vis:command('open ' .. shell_quote(full)) end)
		if not ok2 then vis:info('Files: failed to open ' .. path) end
	end
end

function M.files()
	if not command_exists('fzf') then
		vis:info('Files: fzf not found (install fzf)')
		return
	end
	local dir = project_dir()
	local cmd = picker_command(dir) .. ' 2>/dev/tty'
	local f = io.popen(cmd)
	if not f then
		vis:info('Files: failed to launch fzf')
		return
	end
	local choice = f:read('*l') or ''
	local ok = f:close()
	-- empty/cancel -> do nothing
	if not choice or choice == '' then return end
	-- if fzf returned non-zero (Esc), ignore
	if ok ~= true and ok ~= 0 then
		-- some Lua versions return true/nil/exitcode; treat empty as cancel
		-- only open when we got a real path
	end
	open_path(choice)
end

function M.setup()
	if not vis.command_register then
		vis:info('fuzzy.lua: vis:command_register not available')
		return
	end
	vis:command_register('Files', function() M.files() end, 'Fuzzy find project files (fzf)')
end

return M
