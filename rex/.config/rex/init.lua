-- Tabs
rex.bind("ctrl+pagedown", "client.tab.next")
rex.bind("ctrl+pageup", "client.tab.previous")
-- On macOS, Karabiner turns Ctrl+PgDn/PgUp into these before Rex sees them
rex.bind("ctrl+tab", "client.tab.next")
rex.bind("ctrl+shift+tab", "client.tab.previous")

-- Splits, with the same keys as Ghostty
rex.bind("ctrl+shift+o", "pane.split", { direction = "right" })
rex.bind("ctrl+shift+e", "pane.split", { direction = "down" })

-- Rex keeps these settings in the app, not in this file. Run the actions from
-- the command palette on a new Mac, or after changing a value here.
rex.action{
  name  = "apply_settings",
  title = "Apply My Settings",
  run   = function()
    local set = rex.client.queue
    set("client.setting.terminal.typography.font", { value = "JetBrains Mono" })
    set("client.setting.terminal.typography.size", { value = 15 })
    -- Left Option = Alt, right Option = characters (@ # | \)
    set("client.setting.terminal.keyboard.option", { value = "left_sends_alt" })
    set("client.setting.terminal.selection.copy_on_select", { value = true })
  end,
}

-- Separate from the settings: importing is only needed once per Mac
rex.action{
  name  = "import_theme",
  title = "Import My Theme",
  run   = function()
    rex.client.queue("client.theme.import", {
      path = os.getenv("HOME") .. "/.config/rex/themes/Atom One Light",
    })
  end,
}
