-- Migrated from ~/.config/tmux/tmux.conf. The tmux prefix is ctrl+b.

-- Pressing the prefix twice sends ctrl+b to the program in the pane.
rex.bind("ctrl+b>ctrl+b", "pane.send_key", { key = "ctrl+b" })

-- Config
rex.bind("ctrl+b>r", "client.config.reload")

-- Repeat mode stands in for tmux's `bind -r`: ctrl+b then ctrl+r enters it,
-- enter or escape leaves it.
rex.mode("repeat", { exclusive = true })
rex.bind("ctrl+b>ctrl+r", "client.mode.enter", { name = "repeat" })
rex.bind("repeat/enter", "client.mode.exit")
rex.bind("repeat/escape", "client.mode.exit")

-- Resize panes
rex.bind("ctrl+b>shift+h", "pane.resize", { amount = 7, direction = "left" })
rex.bind("repeat/shift+h", "pane.resize", { amount = 7, direction = "left" })
rex.bind("ctrl+b>shift+j", "pane.resize", { amount = 7, direction = "down" })
rex.bind("repeat/shift+j", "pane.resize", { amount = 7, direction = "down" })
rex.bind("ctrl+b>shift+k", "pane.resize", { amount = 7, direction = "up" })
rex.bind("repeat/shift+k", "pane.resize", { amount = 7, direction = "up" })
rex.bind("ctrl+b>shift+l", "pane.resize", { amount = 7, direction = "right" })
rex.bind("repeat/shift+l", "pane.resize", { amount = 7, direction = "right" })
rex.bind("alt+shift+h", "pane.resize", { amount = 7, direction = "left" })
rex.bind("alt+shift+j", "pane.resize", { amount = 7, direction = "down" })
rex.bind("alt+shift+k", "pane.resize", { amount = 7, direction = "up" })
rex.bind("alt+shift+l", "pane.resize", { amount = 7, direction = "right" })

-- Split panes
rex.bind("ctrl+b>/", "pane.split", { direction = "right" })
rex.bind("ctrl+b>'", "pane.split", { direction = "down" })
rex.bind("alt+/", "pane.split", { direction = "right" })
rex.bind("alt+'", "pane.split", { direction = "down" })

-- Close panes
rex.bind("ctrl+b>x", "pane.close")
rex.bind("alt+x", "pane.close")

-- Tabs
rex.bind("alt+c", "client.tab.new")
rex.bind("alt+p", "client.tab.previous")
rex.bind("alt+n", "client.tab.next")

-- Sidebar
rex.bind("cmd+b", "client.sidebar.toggle")

-- Focus panes. Unlike the tmux originals, these do not check for vim first,
-- so vim never receives alt+h/j/k/l.
rex.bind("alt+h", "pane.focus", { direction = "left" })
rex.bind("alt+j", "pane.focus", { direction = "down" })
rex.bind("alt+k", "pane.focus", { direction = "up" })
rex.bind("alt+l", "pane.focus", { direction = "right" })

-- Lazygit: Alt+G toggles a floating pane running lazygit in the focused pane's directory.
local function focused_dir(ctx)
  if ctx.block_id == nil then return nil end
  local r = rex.block.call("com.superlogical.terminal", "pwd", { block_id = ctx.block_id })
  local p = r and r.pwd
  if p == nil then return nil end
  -- OSC 7 reports file://host/path with percent-encoding.
  p = p:gsub("^file://[^/]*", "")
  return (p:gsub("%%(%x%x)", function(h) return string.char(tonumber(h, 16)) end))
end

rex.action{
  name  = "lazygit",
  title = "Toggle Lazygit",
  run   = function(ctx, args)
    -- Already open in this session: close it instead.
    local list = rex.session.list_blocks{}
    for _, b in ipairs((list and list.blocks) or {}) do
      if b.label == "lazygit-float" then
        rex.call("block.close", { session_id = ctx.session_id, block_id = b.block_id })
        return
      end
    end

    local w, err = rex.session.new_layer{
      bounds = { 0.05, 0.05, 0.9, 0.9 }, -- x, y, width, height as window fractions
      focus  = true,
      layout = rex.layout.block{
        flavor  = "com.superlogical.terminal.shell",
        options = { command = { "lazygit" }, cwd = focused_dir(ctx) },
      },
    }
    if err ~= nil then error(err, 0) end
    rex.session.set_block_label{ block_id = w.block_ids[1], label = "lazygit-float" }
  end,
}
rex.bind("alt+g", "lazygit")

-- New named session: Cmd+Shift+N asks for a name, then opens a session in the
-- focused pane's directory. A blank name lets Rex pick a random one. This
-- replaces the default shortcut for New Window (client.window.new).
rex.action{
  name  = "new_named_session",
  title = "New Named Session…",
  run   = function(ctx, args)
    local name, why, detail = rex.ui.input{
      title       = "New session",
      placeholder = "Name (blank for random)",
      confirm     = "Create session",
    }
    if name == nil then
      if why == "cancelled" or why == "timeout" then return end
      error("couldn't ask for a session name: " .. (detail or why), 0)
    end
    name = name:match("^%s*(.-)%s*$")

    local s, err = rex.call("session.create", {
      label = name ~= "" and name or nil,
      initial_windows = {
        {
          layout = rex.layout.block{
            flavor  = "com.superlogical.terminal.shell",
            options = { cwd = focused_dir(ctx) },
          },
        },
      },
    })
    if err ~= nil then error(err, 0) end
    rex.client.queue("session.select", { session_id = s.session_id })
  end,
}
rex.bind("shift+cmd+n", "new_named_session")
