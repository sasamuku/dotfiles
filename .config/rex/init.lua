rex.bind("cmd+n", "client.tab.new")

-- Ghostty (~/.config/ghostty/config)
rex.bind("ctrl+h", "pane.focus", { direction = "left" })
rex.bind("ctrl+l", "pane.focus", { direction = "right" })

-- WezTerm (~/.config/wezterm/wezterm.lua)
rex.bind("cmd+delete", "pane.send_key", { key = "ctrl+k" })

-- iTerm2 (Default profile, Keyboard Map)
rex.bind("ctrl+2", "pane.send_key", { key = "ctrl+space" })
rex.bind("ctrl+3", "pane.send_key", { key = "esc" })
rex.bind("ctrl+4", "pane.send_key", { key = "ctrl+\\" })
rex.bind("ctrl+5", "pane.send_key", { key = "ctrl+]" })
rex.bind("ctrl+6", "pane.send_key", { key = "ctrl+shift+6" })
rex.bind("ctrl+7", "pane.send_key", { key = "ctrl+shift+-" })
rex.bind("ctrl+8", "pane.send_key", { key = "backspace" })
rex.bind("ctrl+-", "pane.send_key", { key = "ctrl+shift+-" })
