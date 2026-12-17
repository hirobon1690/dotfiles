-- Open File / Open Folder dialog: click once to select, click again to open.
local folder_mode = os.getenv("TMUX_DIALOG") == "folder"
local OK = "Open"
local NO = "Cancel"

-- Inside a tmux popup yazi 26.9.1 takes seconds to quit the normal way. So hand
-- the answer to tmux-file-dialog in a file and end yazi directly; the popup
-- disappears with it, so there is nothing to restore.
local function finish(path)
	if path then
		local f = io.open(os.getenv("TMUX_DIALOG_OUT"), "w")
		f:write(tostring(path), "\n")
		f:close()
	end
	os.execute("kill -KILL $PPID")
end

-- Open Folder picks the highlighted folder. When a file (or nothing) is
-- highlighted, it picks the folder being shown.
local function target()
	local h = cx.active.current.hovered
	return h and h.cha.is_dir and h.url or cx.active.current.cwd
end

function DialogCancel() finish() end
function DialogDone() finish(folder_mode and cx.active.current.cwd or nil) end

-- Folder: go inside. File: choose it (only in the Open File dialog).
function DialogActivate()
	local h = cx.active.current.hovered
	if not h then
		return
	elseif h.cha.is_dir then
		ya.emit("enter", {})
	elseif not folder_mode then
		finish(h.url)
	end
end

function Entity:click(event, up)
	if up or not event.is_left then
		return
	end
	local h = cx.active.current.hovered
	if h and tostring(h.url) == tostring(self._file.url) then
		DialogActivate()
	else
		ya.emit("reveal", { self._file.url })
	end
end

-- Rounded buttons at the bottom right, in place of permissions and position.
local CAP_L, CAP_R = "\u{e0b6}", "\u{e0b4}"
for id = 4, 6 do
	Status:children_remove(id, Status.RIGHT)
end

Status:children_add(function()
	local ok, no = "#bcbcbc", "#af5f5f"
	return ui.Line {
		ui.Span(CAP_L):fg(ok),
		ui.Span(OK):fg("#262626"):bg(ok):bold(),
		ui.Span(CAP_R):fg(ok),
		ui.Span(" "),
		ui.Span(CAP_L):fg(no),
		ui.Span(NO):fg("#ffffff"):bg(no),
		ui.Span(CAP_R):fg(no),
	}
end, 9000, Status.RIGHT)

function Status:click(event, up)
	if up or not event.is_left then
		return
	end
	local right = self._area.x + self._area.w
	local no = right - #NO - 2 -- each button is its text plus two caps
	local ok = no - 1 - #OK - 2
	if event.x >= no then
		DialogCancel()
	elseif event.x >= ok and event.x < no - 1 then
		if folder_mode then
			finish(target())
		else
			DialogActivate()
		end
	end
end

-- Close button at the top right.
Header:children_add(function()
	local c = "#af5f5f"
	return ui.Line {
		ui.Span(CAP_L):fg(c),
		ui.Span("\u{ea76}"):fg("#ffffff"):bg(c),
		ui.Span(CAP_R):fg(c),
	}
end, 9000, Header.RIGHT)

function Header:click(event, up)
	if not up and event.is_left and event.x >= self._area.x + self._area.w - 3 then
		DialogCancel()
	end
end
