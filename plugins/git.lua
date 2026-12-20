-- Git integration for vis
local M = {}

local function git_dir()
	local file = vis.win and vis.win.file
	local path = file and file.path or nil
	if path and path ~= '' then
		local dir = path:match('^(.*)/[^/]+$')
		if dir and dir ~= '' then return dir end
	end
	return os.getenv('PWD') or '.'
end

local function shell_quote(s)
	return "'" .. tostring(s):gsub("'", "'\\''") .. "'"
end

local function run_git(args, opts)
	opts = opts or {}
	local dir = git_dir()
	local cmd = 'cd ' .. shell_quote(dir) .. ' && git ' .. args .. ' 2>&1'
	local f = io.popen(cmd)
	if not f then return nil, 'failed to run git' end
	local out = f:read('*a') or ''
	local ok, why, code = f:close()
	if ok == true then code = 0 end
	if type(ok) == 'number' then code = ok; ok = (code == 0) end
	return out, (ok and 0 or (code or 1))
end

local function show_output(title, text, syntax)
	local out = text
	if out == nil or out == '' then out = '(no output)\n' end
	vis:command('new')
	local win = vis.win
	local file = win and win.file
	if file then
		file.name = title
		file:insert(0, out)
		file.modified = false
	end
	if syntax and win then
		win:set_syntax(syntax)
	end
end

local function info_output(out, prefix)
	out = (out or ''):gsub('%s+$', '')
	if out == '' then out = '(no output)' end
	if #out > 300 then
		show_output(prefix or '[git]', out .. '\n', nil)
	else
		vis:info((prefix and (prefix .. ': ') or '') .. out)
	end
end

function M.status()
	local out, code = run_git('status --short --branch')
	if code ~= 0 then vis:info('GitStatus: ' .. (out or 'error'):gsub('%s+$', '')) return end
	show_output('[git status]', out, 'diff')
end

function M.diff()
	local out, code = run_git('diff --no-color')
	if out == nil or out:gsub('%s+', '') == '' then
		local staged = select(1, run_git('diff --no-color --cached'))
		if staged and staged:gsub('%s+', '') ~= '' then
			show_output('[git diff --cached]', staged, 'diff')
			return
		end
		vis:info('GitDiff: no changes')
		return
	end
	show_output('[git diff]', out, 'diff')
end

function M.log()
	local out, code = run_git('--no-pager log --oneline --graph --decorate -n 50')
	if code ~= 0 then vis:info('GitLog: ' .. (out or 'error'):gsub('%s+$', '')) return end
	show_output('[git log]', out, nil)
end

function M.branch()
	local out, code = run_git('branch --show-current 2>/dev/null || git rev-parse --abbrev-ref HEAD')
	if code ~= 0 then vis:info('GitBranch: ' .. (out or 'error'):gsub('%s+$', '')) return end
	local extra = select(1, run_git('branch -vv --list'))
	local msg = (out or ''):gsub('%s+$', '')
	if extra and extra:gsub('%s+', '') ~= '' then
		show_output('[git branch]', extra, nil)
		vis:info('Git branch: ' .. msg)
	else
		vis:info('Git branch: ' .. msg)
	end
end

function M.setup()
	if not vis.command_register then
		vis:info('git.lua: vis:command_register not available')
		return
	end
	vis:command_register('GitStatus', function() M.status() end, 'Show git status')
	vis:command_register('GitDiff', function() M.diff() end, 'Show git diff')
	vis:command_register('GitLog', function() M.log() end, 'Show git log')
	vis:command_register('GitBranch', function() M.branch() end, 'Show git branch')
end

return M
