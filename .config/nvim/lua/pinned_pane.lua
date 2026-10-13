-- Open a highlighted filename in a pane pinned beforehand (one pin per tab).

local M = {}

local function is_normal_win(win)
	local buf = vim.api.nvim_win_get_buf(win)
	return vim.api.nvim_win_get_config(win).relative == "" and vim.bo[buf].buftype == ""
end

function M.is_pinned(win)
	return vim.t.pinned_win == (win or vim.api.nvim_get_current_win())
end

function M.pin()
	if M.is_pinned() then
		vim.t.pinned_win = nil
		vim.notify("Pinned pane: cleared")
	else
		vim.t.pinned_win = vim.api.nvim_get_current_win()
		vim.notify("Pinned pane: set")
	end
	vim.cmd.redrawstatus({ bang = true })
end

-- Pinned pane if still open, otherwise the previous (or first) normal file window in this tab.
local function target_win()
	local pinned = vim.t.pinned_win
	if pinned and vim.api.nvim_win_is_valid(pinned) then
		return pinned
	end

	local current = vim.api.nvim_get_current_win()
	local previous = vim.fn.win_getid(vim.fn.winnr("#"))
	if previous ~= 0 and previous ~= current and is_normal_win(previous) then
		return previous
	end
	for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
		if win ~= current and is_normal_win(win) then
			return win
		end
	end
	if is_normal_win(current) then
		return current
	end
end

-- "`./app/models/user.rb:42:5`," -> "./app/models/user.rb", 42, 5
local function parse(text)
	text = vim.trim(text):gsub("^[%s\"'`(%[<{@]+", ""):gsub("[%s\"'`)%]>},;.]+$", "")

	local path, line, col = text:match("^(.-):(%d+):(%d+)")
	if not path then
		path, line = text:match("^(.-):(%d+)")
	end
	if not path then
		path, line = text:match("^(.-)#L(%d+)")
	end
	path = (path or text):gsub(":$", "")

	return path, tonumber(line), tonumber(col)
end

-- Terminal buffers are named "term://<cwd>//<pid>:<cmd>"; paths printed there are relative to <cwd>.
local function source_dirs()
	local dirs = {}
	local term_cwd = vim.api.nvim_buf_get_name(0):match("^term://(.-)//%d+:")
	if term_cwd then
		table.insert(dirs, vim.fn.expand(term_cwd))
	end
	table.insert(dirs, vim.fn.getcwd())
	table.insert(dirs, vim.fs.root(vim.fn.getcwd(), ".git"))
	return dirs
end

local function resolve(path)
	path = vim.fn.expand(path)
	local variants = { path }
	local without_diff_prefix = path:match("^[ab]/(.+)")
	if without_diff_prefix then
		table.insert(variants, without_diff_prefix)
	end

	for _, variant in ipairs(variants) do
		if variant:sub(1, 1) == "/" then
			if vim.fn.filereadable(variant) == 1 then
				return variant
			end
		else
			for _, dir in ipairs(source_dirs()) do
				local candidate = vim.fs.normalize(dir .. "/" .. variant)
				if vim.fn.filereadable(candidate) == 1 then
					return candidate
				end
			end
		end
	end
end

local function selected_text()
	local mode = vim.fn.mode()
	if mode == "v" or mode == "V" or mode == "\22" then
		-- Join without separator so a path wrapped across terminal lines stays whole
		local lines = vim.fn.getregion(vim.fn.getpos("v"), vim.fn.getpos("."), { type = mode })
		vim.api.nvim_feedkeys(vim.keycode("<Esc>"), "nx", false)
		return table.concat(lines, "")
	end
	return vim.fn.expand("<cWORD>")
end

-- Open the selection (or the WORD under cursor) in the pinned pane and focus it.
-- Falls back to Telescope find_files pre-filled with the text when it isn't a readable file.
function M.open()
	local text = selected_text()
	if text == "" then
		return
	end
	local path, line, col = parse(text)
	local resolved = resolve(path)

	local win = target_win()
	if not win then
		vim.notify("Pinned pane: no target, pin one with <leader>pp", vim.log.levels.WARN)
		return
	end
	if vim.wo[win].winfixbuf then
		vim.notify("Pinned pane: target is locked (winfixbuf)", vim.log.levels.WARN)
		return
	end

	vim.api.nvim_set_current_win(win)

	if not resolved then
		require("telescope.builtin").find_files({ default_text = path })
		return
	end

	local ok, err = pcall(vim.cmd.edit, vim.fn.fnameescape(resolved))
	if not ok then
		vim.notify(err, vim.log.levels.ERROR)
		return
	end
	if line then
		line = math.min(line, vim.api.nvim_buf_line_count(0))
		vim.api.nvim_win_set_cursor(0, { line, math.max((col or 1) - 1, 0) })
		vim.cmd("normal! zz")
	end
end

return M
