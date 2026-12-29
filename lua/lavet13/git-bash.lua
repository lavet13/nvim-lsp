-- Finds bash.exe from Git for Windows. Read by Neovim (set.lua) and WezTerm
-- (.wezterm/wezterm.lua), so it uses plain Lua only: no `vim`, no `wezterm`.

-- os.getenv returns nil for a variable that isn't set; `or` gives the usual value then
local program_files = os.getenv("ProgramFiles") or "C:/Program Files"
local local_app_data = os.getenv("LOCALAPPDATA") or ""

local candidates = {
	program_files .. "/Git/bin/bash.exe", -- winget, or the installer "for all users"
	local_app_data .. "/Programs/Git/bin/bash.exe", -- the installer "only for me"
	"G:/Programs/Git/bin/bash.exe", -- the old desktop
}

-- the first one that exists: io.open returns nil for a missing file
for _, path in ipairs(candidates) do
	local file = io.open(path, "rb")
	if file then
		file:close()
		-- `(…)` keeps only gsub's first result; the second is the number of replacements
		return (path:gsub("\\", "/"))
	end
end

-- not found. `false`, not nil: `require` turns a nil result into `true`
return false
