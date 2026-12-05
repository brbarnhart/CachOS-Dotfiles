-- Autocommand to check git status
vim.api.nvim_create_autocmd("VimEnter", {
	callback = function()
		-- Verify if the current directory is a git repo.
		-- List form skips 'shell', so fish startup noise cannot leak into the result.
		vim.fn.system({ "git", "rev-parse", "--is-inside-work-tree" })
		if vim.v.shell_error ~= 0 then
			return
		end

		-- Perform an async fetch to avoid startup lag
		vim.fn.jobstart({ "git", "fetch" }, {
			on_exit = function()
				-- Get the number of commits the remote is ahead of local HEAD.
				-- No upstream (or any other git failure) leaves this non-numeric.
				local count_str = vim.fn.system({ "git", "rev-list", "--count", "HEAD..@{u}" })
				local count = vim.v.shell_error == 0 and tonumber(count_str) or nil

				if count and count > 0 then
					vim.schedule(function()
						vim.notify(
							"󰊢 " .. count .. " new commit(s) available on remote.",
							vim.log.levels.INFO,
							{ title = "Git Status", icon = "󰊢" }
						)
					end)
				end
			end,
		})
	end,
})

local cursorline_group = vim.api.nvim_create_augroup("CursorLineControl", { clear = true })

vim.api.nvim_create_autocmd({ "WinEnter", "BufEnter" }, {
	group = cursorline_group,
	callback = function()
		vim.opt_local.cursorline = true
	end,
})

vim.api.nvim_create_autocmd({ "WinLeave" }, {
	group = cursorline_group,
	callback = function()
		vim.opt_local.cursorline = false
	end,
})

local group = vim.api.nvim_create_augroup("autosave", {})

-- Notification to say when a file is saved by autosave
vim.api.nvim_create_autocmd("User", {
	pattern = "AutoSaveWritePre",
	group = group,
	callback = function(opts)
		if opts.data.saved_buffer ~= nil then
			local filename = vim.fn.expand("%:t")
			print("Saved '" .. filename .. "' at " .. vim.fn.strftime("%H:%M:%S"))
		end
	end,
})

-- Notification when enabling/disabling autosave for a buffer
vim.api.nvim_create_autocmd("User", {
	pattern = "AutoSaveEnable",
	group = group,
	callback = function()
		print("AutoSave enabled")
	end,
})

vim.api.nvim_create_autocmd("User", {
	pattern = "AutoSaveDisable",
	group = group,
	callback = function()
		print("AutoSave disabled")
	end,
})

vim.api.nvim_create_autocmd("FileType", {
	pattern = { "markdown", "text" },
	callback = function()
		vim.opt_local.wrap = true
		vim.opt_local.linebreak = true
		vim.opt_local.breakindent = true
		vim.keymap.set({ "n", "v" }, "j", "gj", { buffer = true, silent = true })
		vim.keymap.set({ "n", "v" }, "k", "gk", { buffer = true, silent = true })
	end,
})
