-- Optional LSP integration for vis
-- Prefers vis-lspc (https://gitlab.com/muhq/vis-lspc) when installed/compatible.
-- This module is defensive: it never hard-errors if LSP is unavailable.

local M = {}
M.enabled = false
M.reason = nil

local function command_exists(cmd)
	local f = io.popen('command -v ' .. cmd .. ' 2>/dev/null')
	if not f then return false end
	local out = f:read('*a') or ''
	f:close()
	return out:match('%S') ~= nil
end

local function find_lspc()
	-- Common names/paths
	local candidates = { 'vis-lspc', 'vis-lsp' }
	for _, c in ipairs(candidates) do
		if command_exists(c) then return c end
	end
	-- common local install locations
	local home = os.getenv('HOME') or ''
	local paths = {
		home .. '/.config/vis/vis-lspc/vis-lspc.lua',
		home .. '/.local/share/vis-lspc/vis-lspc.lua',
	}
	for _, p in ipairs(paths) do
		local f = io.open(p, 'r')
		if f then f:close(); return p end
	end
	return nil
end

local function server_available(cmd)
	return command_exists(cmd)
end

local function report_status()
	local servers = {
		{ name = 'clangd (C/C++)', cmd = 'clangd' },
		{ name = 'lua-language-server (Lua)', cmd = 'lua-language-server' },
		{ name = 'pylsp (Python)', cmd = 'pylsp' },
		{ name = 'typescript-language-server (JS/TS)', cmd = 'typescript-language-server' },
		{ name = 'rust-analyzer (Rust)', cmd = 'rust-analyzer' },
		{ name = 'gopls (Go)', cmd = 'gopls' },
	}
	local lines = { 'LSP status:' }
	if M.enabled then
		table.insert(lines, '  vis-lspc: loaded (' .. tostring(M.backend) .. ')')
	else
		table.insert(lines, '  vis-lspc: not active (' .. tostring(M.reason or 'not found') .. ')')
	end
	for _, s in ipairs(servers) do
		table.insert(lines, string.format('  %-35s %s', s.name, server_available(s.cmd) and 'found' or 'missing'))
	end
	vis:message(table.concat(lines, '\n'))
end

local function register_fallback_commands()
	if not vis.command_register then return end
	local function unavailable()
		vis:info('LSP: not available. ' .. (M.reason or 'Install a compatible vis-lspc and language servers. See README.'))
	end
	vis:command_register('LspInfo', function() report_status() end, 'Show LSP integration status')
	vis:command_register('LspFormat', function() unavailable() end, 'Format (requires LSP client)')
	vis:command_register('LspReferences', function() unavailable() end, 'Find references (requires LSP client)')
end

local function try_load_lspc()
	local found = find_lspc()
	if not found then
		M.reason = 'vis-lspc not found (not packaged in Void; manual install required).'
		return false
	end

	-- If it's a Lua file path, try to load it
	if found:match('%.lua$') then
		local ok, err = pcall(dofile, found)
		if ok then
			M.enabled = true
			M.backend = found
			return true
		end
		M.reason = 'found ' .. found .. ' but failed to load: ' .. tostring(err)
		return false
	end

	-- Command exists on PATH: try requiring common module name
	-- vis-lspc is typically used as a vis plugin module; attempt require('vis-lspc')
	local ok, mod = pcall(require, 'vis-lspc')
	if ok and mod then
		M.enabled = true
		M.backend = 'require(vis-lspc)'
		-- Some versions expose setup/init
		if type(mod) == 'table' and type(mod.setup) == 'function' then
			pcall(mod.setup)
		end
		return true
	end

	-- Last resort: it may be a standalone helper; we can't integrate without the Lua module.
	M.reason = 'vis-lspc command found but Lua module could not be required (compatibility unknown for Vis 0.9).'
	return false
end

function M.setup()
	register_fallback_commands()
	local ok = try_load_lspc()
	if ok then
		vis:info('LSP: vis-lspc loaded')
		-- If the client defines commands/mappings, we leave them. Provide status command.
		if vis.command_register then
			pcall(vis.command_register, vis, 'LspInfo', function() report_status() end, 'Show LSP integration status')
		end
		return
	end
	-- Not available: keep silent on startup except debug; status is available via :LspInfo
end

return M
