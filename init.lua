-- Rex config, migrated from Ghostty (~/.config/ghostty/config).

-- cmd+k clears the terminal (as in Ghostty); the session picker moves to shift+cmd+k.
rex.bind("cmd+k", "com.superlogical.terminal.clear")
rex.bind("shift+cmd+k", "session.switch")

local HOME  = os.getenv("HOME")
local SHELL = "com.superlogical.terminal.shell"

local function expand(path)
  return (path:gsub("^~", HOME))
end

-- Folders are per machine: install.sh asks for them and writes
-- ~/.config/rex/folders.lua, which is not in git. Without it, everything uses ~.
--   default_dir:   where new tabs and splits start
--   project_roots: folders listed in the cmd+t picker, with their sub-folders
local folders = { default_dir = "~", project_roots = { "~" } }
do
  local ok, user = pcall(dofile, HOME .. "/.config/rex/folders.lua")
  if ok and type(user) == "table" then
    folders.default_dir   = user.default_dir or folders.default_dir
    folders.project_roots = user.project_roots or folders.project_roots
  end
end
local DEFAULT_DIR   = expand(folders.default_dir)
local PROJECT_ROOTS = {}
for i, root in ipairs(folders.project_roots) do PROJECT_ROOTS[i] = expand(root) end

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

-- cmd+t: pick a project and open it in a new tab.
-- The list starts with the default folder and each project root, so cmd+t then
-- Enter gives a plain tab in the default folder. Escape cancels.
rex.action{
  name  = "open_project",
  title = "Open Project",
  run   = function(ctx, args)
    local items, seen, is_root = {}, {}, {}
    local function add_root(path)
      if seen[path] then return end
      seen[path], is_root[path] = true, true
      local short = (path:sub(1, #HOME) == HOME) and ("~" .. path:sub(#HOME + 1)) or path
      items[#items + 1] = { id = path, title = path:match("([^/]+)$") or path,
                            subtitle = short, icon = "terminal" }
    end
    add_root(DEFAULT_DIR)
    for _, root in ipairs(PROJECT_ROOTS) do add_root(root) end
    for _, root in ipairs(PROJECT_ROOTS) do
      local r = rex.exec({ "ls", "-1p", root })
      if r and r.ok then
        for line in r.stdout:gmatch("[^\n]+") do
          local name = line:match("^(.-)/$")  -- folders only
          local path = name and (root .. "/" .. name)
          if name and name:sub(1, 1) ~= "." and not seen[path] then
            seen[path] = true
            items[#items + 1] = { id = path, title = name, icon = "folder",
                                  detail = root:match("([^/]+)$") }
          end
        end
      end
    end
    local path = rex.ui.pick{ title = "Open Project", items = items }
    if not path or type(path) ~= "string" then return end
    open_tab(ctx, path, (not is_root[path]) and path:match("([^/]+)$") or nil)
  end,
}
rex.bind("cmd+t", "open_project")
rex.bind("shift+cmd+o", "open_project")

-- Plain new tab in the default folder, no picker (command palette: "New Tab in Default Folder").
rex.action{
  name  = "new_tab_workspace",
  title = "New Tab in Default Folder",
  run   = function(ctx, args) open_tab(ctx, DEFAULT_DIR) end,
}

-- Splits also start in the default folder.
rex.action{
  name  = "split_workspace",
  title = "Split Pane in Default Folder",
  args  = { dir = "string" },  -- right | left | down | up
  run   = function(ctx, args)
    local horiz  = (args.dir == "right" or args.dir == "left")
    local before = (args.dir == "left" or args.dir == "up")
    local _, err = rex.session.new_split{
      anchor_id = ctx.block_id,
      direction = horiz and "horizontal" or "vertical",
      side      = before and "before" or "after",
      focus     = true,
      layout    = rex.layout.block{ flavor = SHELL, options = { cwd = DEFAULT_DIR } },
    }
    if err ~= nil then error(err, 0) end
  end,
}
rex.bind("cmd+d",           "split_workspace", { dir = "right" })
rex.bind("shift+cmd+d",     "split_workspace", { dir = "down" })
rex.bind("shift+cmd+left",  "split_workspace", { dir = "left" })
rex.bind("shift+cmd+up",    "split_workspace", { dir = "up" })

-- Let Rex auto-resume Claude Code sessions in the project folders after a restart.
rex.set("resume.trust.claude.dir", PROJECT_ROOTS)
