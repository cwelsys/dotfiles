--- @since 26.8.15

local function handed_off(files)
	local status = Command("nvim-open")
		:arg("--existing")
		:arg(files)
		:stdin(Command.NULL)
		:stdout(Command.NULL)
		:stderr(Command.NULL)
		:status()
	return status and status.success
end

local function edit_here(files)
	local permit = ui.hide()
	local status, err = Command("sh")
		:arg({ "-c", '${EDITOR:-vi} "$@"', "sh" })
		:arg(files)
		:stdin(Command.INHERIT)
		:stdout(Command.INHERIT)
		:stderr(Command.INHERIT)
		:status()
	permit:drop()

	if not status then
		ya.notify({ title = "nvim-open", content = tostring(err), timeout = 5, level = "error" })
	end
end

return {
	setup = function(self)
		ps.sub_remote("nvim-open", function(files)
			local args = {}
			for i, file in ipairs(files) do
				args[i] = ya.quote(file)
			end
			ya.emit("plugin", { self._id, table.concat(args, " ") })
		end)
	end,

	entry = function(_, job)
		local files = {}
		for i, file in ipairs(job.args) do
			files[i] = tostring(file)
		end
		if #files > 0 and not handed_off(files) then
			edit_here(files)
		end
	end,
}
