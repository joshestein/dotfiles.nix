--- @since 26.9.1

local function setup()
	ps.sub("cd", function()
		local cwd = cx.active.current.cwd

		-- Don't show hidden folders in home
		if tostring(cwd) == os.getenv("HOME") then
			ya.emit("hidden", { "hide" })
		else
			ya.emit("hidden", { "show" })
		end

		if cwd:ends_with("Downloads") then
			ya.emit("sort", { "mtime", reverse = true, dir_first = false })
		else
			ya.emit("sort", { "alphabetical", reverse = false, dir_first = true })
		end
	end)
end

return { setup = setup }
