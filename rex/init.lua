-- Rex config, migrated from Herdr (~/.config/herdr/config.toml) and Ghostty.

-- Herdr prefix f19: pressing it twice sends f19 to the program.
rex.bind("f19>f19", "pane.send_key", { key = "f19" })

-- Herdr prefix bindings
rex.bind("f19>c", "client.tab.new")
rex.bind("f19>r", "client.tab.rename")
rex.bind("f19>h", "pane.split", { direction = "right" })
rex.bind("f19>v", "pane.split", { direction = "down" })
rex.bind("f19>enter", "pane.zoom")
rex.bind("f19>y", "pane.copy_mode.enter")
rex.bind("f19>s", "client.mode.enter", { name = "resize" })

-- Herdr resize mode
rex.mode("resize", { exclusive = true })
rex.bind("resize/enter", "client.mode.exit")
rex.bind("resize/escape", "client.mode.exit")
rex.bind("resize/left", "pane.resize", { direction = "left" })
rex.bind("resize/down", "pane.resize", { direction = "down" })
rex.bind("resize/up", "pane.resize", { direction = "up" })
rex.bind("resize/right", "pane.resize", { direction = "right" })

-- Herdr-splits replacements: move between panes and resize them, vim-style.
-- These keys no longer reach programs (Neovim, shells) in the pane.
rex.bind("ctrl+h", "pane.focus.left")
rex.bind("ctrl+j", "pane.focus.down")
rex.bind("ctrl+k", "pane.focus.up")
rex.bind("ctrl+l", "pane.focus.right")
rex.bind("alt+h", "pane.resize", { direction = "left" })
rex.bind("alt+j", "pane.resize", { direction = "down" })
rex.bind("alt+k", "pane.resize", { direction = "up" })
rex.bind("alt+l", "pane.resize", { direction = "right" })

-- Project picker (replaces simple-switcher's Open Project): fuzzy-pick a git
-- repo under ~/projects and switch to its own session (created if needed).

-- Rex's docs don't spell out the result fields of session.list/create,
-- so these helpers accept the likely shapes.
local function dump(v, depth)
  depth = depth or 0
  if type(v) ~= "table" or depth > 3 then return tostring(v) end
  local parts = {}
  for k, x in pairs(v) do
    table.insert(parts, tostring(k) .. "=" .. dump(x, depth + 1))
  end
  return "{" .. table.concat(parts, ", ") .. "}"
end

local function session_id_of(s)
  if type(s) ~= "table" then return nil end
  local id = s.session_id or s.id
  if id == nil and type(s.session) == "table" then
    id = s.session.session_id or s.session.id
  end
  return id
end

local function find_session(label)
  local res = rex.call("session.list")
  if type(res) ~= "table" then return nil end
  local list = res.sessions or res
  for _, s in ipairs(list) do
    if type(s) == "table" and (s.label == label or s.name == label) then
      return session_id_of(s)
    end
  end
  return nil
end

rex.action{
  name  = "open_project",
  title = "Open Project…",
  run = function(ctx, args)
    local home = os.getenv("HOME")
    local root = home .. "/projects"
    local r, err = rex.exec(
      { "/opt/homebrew/bin/fd", "-H", "-t", "d", "--prune", "^\\.git$", root },
      { timeout = 20 }
    )
    if r == nil then error(err, 0) end
    if not r.ok then error("fd failed: " .. (r.stderr or ""), 0) end

    local items = {}
    for line in r.stdout:gmatch("[^\n]+") do
      local repo = line:gsub("/%.git/?$", "")
      local rel = repo:sub(#root + 2)
      table.insert(items, {
        id = repo,
        title = rel,
        subtitle = "~" .. repo:sub(#home + 1),
        icon = "folder",
      })
    end
    table.sort(items, function(a, b) return a.title < b.title end)

    local dir = rex.ui.pick{
      title       = "Open project",
      placeholder = "Filter projects",
      items       = items,
    }
    if dir == nil then return end

    -- One session per project, labelled with the repo's folder name.
    -- Reuse it if it already exists; otherwise create it in the repo folder.
    local name = dir:match("([^/]+)$")
    local layout = rex.layout.block{
      flavor  = "com.superlogical.terminal.shell",
      options = { cwd = dir },
    }

    local target = find_session(name)
    if target == nil then
      -- Create the session with its first window already in the repo folder.
      local created, cerr = rex.call("session.create", {
        label = name,
        initial_windows = { { layout = layout } },
      })
      if created == nil then
        -- Fallback: create an empty session, then add the window to it.
        created, cerr = rex.call("session.create", { label = name })
        if created == nil then error("session.create failed: " .. tostring(cerr), 0) end
        target = session_id_of(created) or find_session(name)
        if target == nil then error("no session id in: " .. dump(created), 0) end
        local w, werr = rex.session.new_window{ session_id = target, layout = layout }
        if w == nil then error("new_window failed: " .. tostring(werr), 0) end
      else
        target = session_id_of(created) or find_session(name)
        if target == nil then error("no session id in: " .. dump(created), 0) end
      end
    end

    -- Switch this Rex window to the project's session once run returns.
    local ok, qerr = pcall(rex.client.queue, "session.select", { session_id = target })
    if not ok then
      local p, perr = rex.client.perform{ action = "session.select", args = { session_id = target } }
      if p == nil then
        error("switching session failed: " .. tostring(qerr) .. " / " .. tostring(perr), 0)
      end
    end
  end,
}
rex.bind("f19>p", "open_project")

-- Make the app show a tab. session.focus_window only changes the server's
-- active window; Rex.app keeps showing its own tab until told to switch.
local function show_tab(session_id, window_id)
  rex.session.focus_window{ window_id = window_id }
  local ok, qerr = pcall(rex.client.queue, "session.select",
    { session_id = session_id, window_id = window_id })
  if not ok then error("switching tab failed: " .. tostring(qerr), 0) end
end

-- Tab picker: fuzzy-pick another tab (Rex "window") in this session.
rex.action{
  name  = "switch_tab",
  title = "Switch Tab…",
  run = function(ctx, args)
    local view, err = rex.session.view{}
    if err ~= nil then error(err, 0) end

    local items = {}
    for i, w in ipairs(view.windows or {}) do
      if w.window_id ~= view.active_window_id then
        table.insert(items, {
          id = w.window_id,
          title = (w.label ~= nil and w.label ~= "") and w.label or ("Tab " .. i),
          detail = tostring(i),
          icon = "terminal",
        })
      end
    end
    if #items == 0 then return end

    local target = rex.ui.pick{
      title       = "Switch tab",
      placeholder = "Filter tabs",
      items       = items,
    }
    if target == nil then return end

    show_tab(ctx.session_id, target)
  end,
}
rex.bind("f19>t", "switch_tab")

-- Jump back to the previously focused tab, using Rex's own focus history.
rex.action{
  name  = "last_tab",
  title = "Last Tab",
  run = function(ctx, args)
    local view, err = rex.session.view{}
    if err ~= nil then error(err, 0) end

    local res, rerr = rex.call("focus_history.reverse", {
      session_id    = ctx.session_id,
      not_window_id = view.active_window_id,
    })
    if rerr ~= nil then error(rerr, 0) end
    if res == nil or not res.reversed then return end -- no earlier tab
    show_tab(res.session_id or ctx.session_id, res.window_id)
  end,
}
rex.bind("f19>o", "last_tab")
