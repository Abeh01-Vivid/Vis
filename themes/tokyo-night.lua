-- Tokyo Night (Storm-inspired) theme for vis
-- Palette: https://github.com/folke/tokyonight.nvim (Storm)
local lexers = vis.lexers

local colors = {
	bg        = '#24283b',
	bg_dark   = '#1f2335',
	bg_high   = '#292e42',
	bg_sel    = '#364a82',
	fg        = '#c0caf5',
	fg_dark   = '#a9b1d6',
	comment   = '#565f89',
	blue      = '#7aa2f7',
	cyan      = '#7dcfff',
	purple    = '#bb9af7',
	green     = '#9ece6a',
	yellow    = '#e0af68',
	orange    = '#ff9e64',
	red       = '#f7768e',
	teal      = '#1abc9c',
	git_add   = '#9ece6a',
	git_del   = '#f7768e',
	git_change= '#e0af68',
}

lexers.colors = colors

local fg = ',fore:' .. colors.fg .. ','
local bg = ',back:' .. colors.bg .. ','

-- Core UI styles
lexers.STYLE_DEFAULT = bg .. fg
lexers.STYLE_NOTHING = 'back:' .. colors.bg
lexers.STYLE_CLASS = 'fore:' .. colors.orange
lexers.STYLE_COMMENT = 'fore:' .. colors.comment .. ',italics'
lexers.STYLE_CONSTANT = 'fore:' .. colors.orange
lexers.STYLE_DEFINITION = 'fore:' .. colors.blue
lexers.STYLE_ERROR = 'fore:' .. colors.red .. ',bold'
lexers.STYLE_FUNCTION = 'fore:' .. colors.blue
lexers.STYLE_KEYWORD = 'fore:' .. colors.purple
lexers.STYLE_LABEL = 'fore:' .. colors.cyan
lexers.STYLE_NUMBER = 'fore:' .. colors.orange
lexers.STYLE_OPERATOR = 'fore:' .. colors.cyan
lexers.STYLE_REGEX = 'fore:' .. colors.teal
lexers.STYLE_STRING = 'fore:' .. colors.green
lexers.STYLE_PREPROCESSOR = 'fore:' .. colors.cyan
lexers.STYLE_TAG = 'fore:' .. colors.red
lexers.STYLE_TYPE = 'fore:' .. colors.cyan
lexers.STYLE_VARIABLE = 'fore:' .. colors.fg
lexers.STYLE_WHITESPACE = 'fore:#3b4261'
lexers.STYLE_EMBEDDED = 'fore:' .. colors.cyan .. ',back:' .. colors.bg_dark
lexers.STYLE_IDENTIFIER = fg

-- UI elements
lexers.STYLE_LINENUMBER = 'fore:#3b4261,back:' .. colors.bg
lexers.STYLE_LINENUMBER_CURSOR = 'fore:' .. colors.orange .. ',back:' .. colors.bg .. ',bold'
lexers.STYLE_CURSOR = 'fore:' .. colors.bg .. ',back:' .. colors.fg
lexers.STYLE_CURSOR_PRIMARY = 'fore:' .. colors.bg_dark .. ',back:' .. colors.blue .. ',bold'
lexers.STYLE_CURSOR_LINE = 'back:' .. colors.bg_high
lexers.STYLE_COLOR_COLUMN = 'back:' .. colors.bg_high
lexers.STYLE_SELECTION = 'back:' .. colors.bg_sel
lexers.STYLE_STATUS = 'fore:' .. colors.fg_dark .. ',back:' .. colors.bg_dark
lexers.STYLE_STATUS_FOCUSED = 'fore:' .. colors.bg_dark .. ',back:' .. colors.blue .. ',bold'
lexers.STYLE_SEPARATOR = 'fore:' .. colors.comment .. ',back:' .. colors.bg_dark
lexers.STYLE_INFO = 'fore:' .. colors.blue .. ',bold'
lexers.STYLE_EOF = 'fore:' .. colors.comment

-- Diff
lexers.STYLE_ADDITION = 'fore:' .. colors.git_add
lexers.STYLE_DELETION = 'fore:' .. colors.git_del
lexers.STYLE_CHANGE = 'fore:' .. colors.git_change

-- CSS
lexers.STYLE_PROPERTY = lexers.STYLE_ATTRIBUTE
lexers.STYLE_PSEUDOCLASS = 'fore:' .. colors.purple
lexers.STYLE_PSEUDOELEMENT = 'fore:' .. colors.purple

-- HTML
lexers.STYLE_TAG_UNKNOWN = lexers.STYLE_TAG .. ',italics'
lexers.STYLE_ATTRIBUTE_UNKNOWN = 'fore:' .. colors.yellow .. ',italics'

-- Latex, TeX, and Texinfo
lexers.STYLE_COMMAND = lexers.STYLE_KEYWORD
lexers.STYLE_COMMAND_SECTION = lexers.STYLE_CLASS
lexers.STYLE_ENVIRONMENT = lexers.STYLE_TYPE
lexers.STYLE_ENVIRONMENT_MATH = lexers.STYLE_NUMBER

-- Markdown
lexers.STYLE_HEADING = 'fore:' .. colors.blue .. ',bold'
for i = 1, 6 do lexers['STYLE_HEADING_H' .. i] = lexers.STYLE_HEADING end
lexers.STYLE_BOLD = 'bold'
lexers.STYLE_ITALIC = 'italics'
lexers.STYLE_LIST = 'fore:' .. colors.cyan
lexers.STYLE_LINK = 'fore:' .. colors.blue .. ',underlined'
lexers.STYLE_REFERENCE = 'fore:' .. colors.purple
lexers.STYLE_CODE = 'fore:' .. colors.green .. ',back:' .. colors.bg_dark
lexers.STYLE_HR = 'fore:' .. colors.comment

-- Makefile
lexers.STYLE_TARGET = 'fore:' .. colors.blue

-- Output / messages
lexers.STYLE_FILENAME = 'fore:' .. colors.blue
lexers.STYLE_LINE = 'fore:' .. colors.orange
lexers.STYLE_COLUMN = 'fore:' .. colors.orange
lexers.STYLE_MESSAGE = 'fore:' .. colors.fg

-- Python
lexers.STYLE_KEYWORD_SOFT = 'fore:' .. colors.purple

-- YAML
lexers.STYLE_ERROR_INDENT = 'back:#3b1d2c,fore:' .. colors.red

-- ANSI terminal colors (used by some lexers)
colors.black = colors.bg_dark
colors.red = colors.red
colors.green = colors.green
colors.yellow = colors.yellow
colors.blue = colors.blue
colors.magenta = colors.purple
colors.cyan = colors.cyan
colors.white = colors.fg
