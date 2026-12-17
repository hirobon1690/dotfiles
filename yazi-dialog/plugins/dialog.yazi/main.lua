--- @sync entry
return {
	entry = function(_, job)
		if job.args[1] == "cancel" then
			DialogCancel()
		elseif job.args[1] == "done" then
			DialogDone()
		else
			DialogActivate()
		end
	end,
}
