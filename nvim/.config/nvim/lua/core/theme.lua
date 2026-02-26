local M = {}

local theme_file = vim.fn.stdpath("config") .. "/.theme"
--local default_theme = "lackluster-dark"

-- Load saved theme or return default
function M.get_saved_theme()
	local file = io.open(theme_file, "r")
	if file then
		local theme = file:read("*l")
		file:close()
		return theme or default_theme
	end
	return default_theme
end

-- Save theme to file
function M.save_theme(theme)
	local file = io.open(theme_file, "w")
	if file then
		file:write(theme)
		file:close()
	end
end

-- Apply theme (with fallback on error)
function M.apply_theme(theme)
	local ok, _ = pcall(vim.cmd.colorscheme, theme)
	if not ok then
		vim.cmd.colorscheme(default_theme)
	end
end

-- Load and apply saved theme
function M.load()
	M.apply_theme(M.get_saved_theme())
end

return M
