-- Rex config, migrated from Ghostty (~/.config/ghostty/config).

-- cmd+k clears the terminal (as in Ghostty); the session picker moves to shift+cmd+k.
rex.bind("cmd+k", "com.superlogical.terminal.clear")
rex.bind("shift+cmd+k", "session.switch")

local HOME      = os.getenv("HOME")
local WORKSPACE = HOME .. "/WorkSpace"
local SHELL     = "com.superlogical.terminal.shell"

-- Open a new tab in `path`, labelled `label`, and switch the app to it.
local function open_tab(ctx, path, label)
  local w, err = rex.session.new_window{
    window_label = label,
    layout = rex.layout.block{ flavor = SHELL, options = { cwd = path } },
  }
  if err ~= nil then error(err, 0) end
  -- The server's focus alone doesn't switch the app's tab, so ask the app to show it.
  -- Pause briefly first so the app has received the new tab; otherwise the switch
  -- is sometimes ignored.
  if ctx.client_id then
    rex.exec({ "sleep", "0.2" })
    rex.client.queue("session.select",
      { session_id = ctx.session_id, window_id = w.window_id })
  end
end

-- cmd+t: pick a project under ~/WorkSpace or ~/SelfWorkSpace and open it in a new tab.
-- The first item is ~/WorkSpace itself, so cmd+t then Enter gives a plain tab.
-- Escape cancels without opening a tab.
local PROJECT_ROOTS = { WORKSPACE, HOME .. "/SelfWorkSpace" }
rex.action{
  name  = "open_project",
  title = "Open Project",
  run   = function(ctx, args)
    local items = {
      { id = WORKSPACE, title = "WorkSpace", subtitle = "~/WorkSpace", icon = "terminal" },
      { id = HOME .. "/SelfWorkSpace", title = "SelfWorkSpace", subtitle = "~/SelfWorkSpace", icon = "terminal" },
    }
    for _, root in ipairs(PROJECT_ROOTS) do
      local r = rex.exec({ "ls", "-1p", root })
      if r and r.ok then
        for line in r.stdout:gmatch("[^\n]+") do
          local name = line:match("^(.-)/$")  -- folders only
          if name and name:sub(1, 1) ~= "." then
            items[#items + 1] = { id = root .. "/" .. name, title = name, icon = "folder",
                                  detail = root:match("([^/]+)$") }
          end
        end
      end
    end
    local path = rex.ui.pick{ title = "Open Project", items = items }
    if not path or type(path) ~= "string" then return end
    local is_root = (path == WORKSPACE or path == HOME .. "/SelfWorkSpace")
    open_tab(ctx, path, (not is_root) and path:match("([^/]+)$") or nil)
  end,
}
rex.bind("cmd+t", "open_project")
rex.bind("shift+cmd+o", "open_project")

-- Plain new tab in ~/WorkSpace, no picker (in the command palette as "New Tab in WorkSpace").
rex.action{
  name  = "new_tab_workspace",
  title = "New Tab in WorkSpace",
  run   = function(ctx, args) open_tab(ctx, WORKSPACE) end,
}

-- Splits also start in ~/WorkSpace.
rex.action{
  name  = "split_workspace",
  title = "Split Pane in WorkSpace",
  args  = { dir = "string" },  -- right | left | down | up
  run   = function(ctx, args)
    local horiz  = (args.dir == "right" or args.dir == "left")
    local before = (args.dir == "left" or args.dir == "up")
    local _, err = rex.session.new_split{
      anchor_id = ctx.block_id,
      direction = horiz and "horizontal" or "vertical",
      side      = before and "before" or "after",
      focus     = true,
      layout    = rex.layout.block{ flavor = SHELL, options = { cwd = WORKSPACE } },
    }
    if err ~= nil then error(err, 0) end
  end,
}
rex.bind("cmd+d",           "split_workspace", { dir = "right" })
rex.bind("shift+cmd+d",     "split_workspace", { dir = "down" })
rex.bind("shift+cmd+left",  "split_workspace", { dir = "left" })
rex.bind("shift+cmd+up",    "split_workspace", { dir = "up" })

-- Let Rex auto-resume Claude Code sessions in these folders after a restart.
rex.set("resume.trust.claude.dir", { "~/WorkSpace", "~/SelfWorkSpace" })
