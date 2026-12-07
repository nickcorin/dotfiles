local local_themes = {
	alacritty = true,
	["grok-build"] = true,
}

local M = {
	name = "grok-build",
}

function M.apply_local()
	if local_themes[M.name] then
		vim.cmd.colorscheme(M.name)
	end
end

return M
