-- Vis configuration (Void Linux) - modular, Tokyo Night
-- See README.md for details.

require('vis')

-- Make ~/.config/vis modules discoverable (themes/*, plugins/*)
local config_dir = (os.getenv('XDG_CONFIG_HOME') or ((os.getenv('HOME') or '') .. '/.config')) .. '/vis'
package.path = config_dir .. '/?.lua;'
	.. config_dir .. '/?/init.lua;'
	.. package.path

local function safe_require(name)
	local ok, mod = pcall(require, name)
	if not ok then
		vis:info('visrc: failed to load ' .. name .. ': ' .. tostring(mod))
		return nil
	end
	return mod
end

-- Load modules
local git = safe_require('plugins.git')
local fuzzy = safe_require('plugins.fuzzy')
local clipboard = safe_require('plugins.clipboard')
local statusline = safe_require('plugins.statusline')
local lsp = safe_require('plugins.lsp')

local function setopt(cmd)
	local ok, err = pcall(function() vis:command(cmd) end)
	return ok
end

vis.events.subscribe(vis.events.INIT, function()
	-- Theme (Tokyo Night Storm-inspired)
	setopt('set theme tokyo-night')

	-- Global editor defaults
	setopt('set autoindent on')
	setopt('set ignorecase on')
	-- tabwidth is a window option in vis, but set it globally too for new windows
	pcall(function() vis:command('set tabwidth 4') end)
	pcall(function() vis:command('set expandtab on') end)
end)

vis.events.subscribe(vis.events.WIN_OPEN, function(win)
	-- Per-window defaults
	vis:command('set number on')
	vis:command('set relativenumbers off')
	vis:command('set cursorline on')
	vis:command('set show-tabs on')
	vis:command('set show-spaces off')
	vis:command('set show-newlines off')
	vis:command('set show-eof off')
	vis:command('set autoindent on')
	vis:command('set tabwidth 4')
	vis:command('set expandtab on')
end)

-- Initialize modules (register commands / event handlers)
if git and git.setup then git.setup() end
if fuzzy and fuzzy.setup then fuzzy.setup() end
if clipboard and clipboard.setup then clipboard.setup() end
if statusline and statusline.setup then statusline.setup() end
if lsp and lsp.setup then lsp.setup() end

-- Leader key mappings (Space prefix, normal mode)
-- Note: this makes bare Space a prefix in normal mode.
vis:map(vis.modes.NORMAL, ' f', function() if fuzzy then fuzzy.files() end end, 'Fuzzy file finder')
vis:map(vis.modes.NORMAL, ' g', function() if git then git.status() end end, 'Git status')
vis:map(vis.modes.NORMAL, ' d', function() if git then git.diff() end end, 'Git diff')
vis:map(vis.modes.NORMAL, ' l', function() if git then git.log() end end, 'Git log')
vis:map(vis.modes.NORMAL, ' w', function() vis:command('w') end, 'Save file')
vis:map(vis.modes.NORMAL, ' q', function() vis:command('q') end, 'Quit')

-- Clipboard mappings
vis:map(vis.modes.NORMAL, ' y', function() if clipboard then clipboard.copy() end end, 'Copy to system clipboard')
vis:map(vis.modes.NORMAL, ' p', function() if clipboard then clipboard.paste() end end, 'Paste from system clipboard')
vis:map(vis.modes.VISUAL, ' y', function() if clipboard then clipboard.copy() end end, 'Copy selection to system clipboard')

-- LSP convenience mapping (shows status / future hook)
vis:map(vis.modes.NORMAL, ' i', function() vis:command('LspInfo') end, 'LSP info')
