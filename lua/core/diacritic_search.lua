---NOTE: This is AI generated
local M = {}

M.enabled = false

local char_map = {
	a = "[aàáạảãâầấậẩẫăằắặẳẵ]",
	e = "[eèéẹẻẽêềếệểễ]",
	i = "[iìíịỉĩ]",
	o = "[oòóọỏõôồốộổỗơờớợởỡ]",
	u = "[uùúụủũưừứựửữ]",
	y = "[yỳýỵỷỹ]",
	d = "[dđ]",
}

-- Expands plain ASCII characters while preserving regex escapes (e.g., \v, \c, \w)
local function expand_diacritics(pattern)
	if not pattern or pattern == "" then
		return pattern
	end

	local out = {}
	local i = 1
	local len = #pattern
	local in_brackets = false

	while i <= len do
		local c = pattern:sub(i, i)

		if c == "\\" and i < len then
			-- Preserve escaped sequences like \v, \d, \s, \n intact
			table.insert(out, pattern:sub(i, i + 1))
			i = i + 2
		elseif c == "[" and not in_brackets then
			in_brackets = true
			table.insert(out, c)
			i = i + 1
		elseif c == "]" and in_brackets then
			in_brackets = false
			table.insert(out, c)
			i = i + 1
		elseif not in_brackets then
			local lower = c:lower()
			local group = char_map[lower]
			if group then
				-- Respect uppercase if smartcase is active
				if c:match("%u") and vim.o.smartcase then
					table.insert(out, vim.fn.toupper(group))
				else
					table.insert(out, group)
				end
			else
				table.insert(out, c)
			end
			i = i + 1
		else
			table.insert(out, c)
			i = i + 1
		end
	end

	return table.concat(out)
end

local ns_id = vim.api.nvim_create_namespace("DiacriticSearchPreview")
local saved_view = nil

local function clear_preview()
	vim.api.nvim_buf_clear_namespace(0, ns_id, 0, -1)
end

-- Live incsearch-style highlight & jump while typing
local function update_preview()
	if not M.enabled then
		return
	end
	local cmdtype = vim.fn.getcmdtype()
	if cmdtype ~= "/" and cmdtype ~= "?" then
		return
	end

	clear_preview()
	local raw = vim.fn.getcmdline()
	if raw == "" then
		if saved_view then
			vim.fn.winrestview(saved_view)
		end
		return
	end

	local expanded = expand_diacritics(raw)
	local ok, match_id = pcall(vim.fn.matchadd, "Search", expanded) -- validate regex
	if not ok then
		return
	end
	vim.fn.matchdelete(match_id)

	-- Restore starting cursor before searching so incremental typing stays anchored
	if saved_view then
		vim.fn.winrestview(saved_view)
	end

	local flags = cmdtype == "?" and "b" or ""
	local pos = vim.fn.searchpos(expanded, flags .. "n")
	if pos[1] > 0 then
		vim.api.nvim_win_set_cursor(0, { pos[1], pos[2] - 1 })
		-- Highlight matches in visible window
		local top = vim.fn.line("w0")
		local bot = vim.fn.line("w$")
		for lnum = top, bot do
			local line = vim.api.nvim_buf_get_lines(0, lnum - 1, lnum, false)[1]
			local col = 0
			while true do
				local m = vim.fn.matchstrpos(line, expanded, col)
				if m[2] == -1 then
					break
				end
				vim.api.nvim_buf_set_extmark(0, ns_id, lnum - 1, m[2], {
					end_col = m[3],
					hl_group = "IncSearch",
				})
				col = m[3] > m[2] and m[3] or m[2] + 1
			end
		end
	end
end

function M.toggle()
	M.enabled = not M.enabled
	local state = M.enabled and "ON" or "OFF"
	vim.notify("Diacritic-insensitive search: " .. state, vim.log.levels.INFO, {
		title = "Diacritic Search",
		id = "diacritic_search_toggle",
		icon = "",
	})
end

function M.setup()
	vim.keymap.set("n", "<leader>ud", M.toggle, {
		desc = "Toggle diacritic-insensitive search",
		silent = true,
	})

	local group = vim.api.nvim_create_augroup("DiacriticSearch", { clear = true })

	vim.api.nvim_create_autocmd("CmdlineEnter", {
		group = group,
		pattern = { "/", "?" },
		callback = function()
			if M.enabled then
				saved_view = vim.fn.winsaveview()
			end
		end,
	})

	vim.api.nvim_create_autocmd("CmdlineChanged", {
		group = group,
		pattern = { "/", "?" },
		callback = update_preview,
	})

	vim.api.nvim_create_autocmd("CmdlineLeave", {
		group = group,
		pattern = { "/", "?" },
		callback = function()
			clear_preview()
			if not M.enabled then
				return
			end

			-- Only rewrite if user pressed Enter (not Esc/Ctrl-C)
			if not vim.v.event.abort then
				local raw = vim.fn.getcmdline()
				if raw ~= "" then
					vim.fn.setcmdline(expand_diacritics(raw))
				end
			elseif saved_view then
				vim.fn.winrestview(saved_view)
			end
			saved_view = nil
		end,
	})
end

return M
