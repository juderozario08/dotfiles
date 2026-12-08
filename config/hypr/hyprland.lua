-- $terminal = wezterm
-- $terminalBak = alacritty
-- $browser = firefox
-- $fileManager = nautilus
-- $menu = ~/.config/rofi/scripts/launcher_t3
-- $command = ~/.config/rofi/scripts/launcher_t1
-- $power = ~/.config/rofi/scripts/powermenu_t1

-- require("/home/juderozario/.config/themes/tokyo-night/hyprland.lua")
require("conf.monitors")
require("conf.autostart")
require("conf.environment")
require("conf.lookAndFeel")
require("conf.input")
require("conf.keybindings")
require("conf.windowsAndWorkspaces")

-- screen-ink hotkeys (screen-ink --uninstall removes this)
require("screen_ink")
