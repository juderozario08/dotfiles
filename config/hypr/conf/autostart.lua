-- exec-once = mpvpaper -o "no-audio --loop-playlist" DP-2 ~/wallpaper/videos
-- exec-once = mpvpaper -o "no-audio --loop-playlist" DP-1 ~/wallpaper/videos
-- exec-once = ~/.config/hypr/scripts/wallpaper.sh

hl.on("hyprland.start", function()
    -- caelestia-doctor checks for libs broken by upgrades (notifies if so), then starts the shell (qs -c caelestia)
    hl.exec_cmd("if command -v caelestia-doctor >/dev/null; then caelestia-doctor --startup; else qs -c caelestia -n; fi")
    hl.exec_cmd("hyprpaper")
    hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP")
    hl.exec_cmd("systemctl --user import-environment WAYLAND_DISPLAY XDG_CURRENT_DESKTOP")
    hl.exec_cmd("wl-paste --type text --watch cliphist store")
    hl.exec_cmd("wl-paste --type image --watch cliphist store")
    hl.exec_cmd("~/.config/hypr/scripts/xdg.sh")
    hl.exec_cmd("hyprctl setcursor Bibata-Modern-Ice 24")
    hl.exec_cmd("swaync")
    hl.exec_cmd("emacs")
    hl.exec_cmd("nm-applet")
    -- Live video wallpapers: VA-API hardware decode on the RX 9070 XT (renderD128), pause when covered (-p)
    hl.exec_cmd([[mpvpaper -p -o "no-audio loop hwdec=vaapi vaapi-device=/dev/dri/renderD128 vo=gpu-next" DP-2 ~/wallpaper/videos/Rainy-Evening-4K.mp4]])
    hl.exec_cmd([[mpvpaper -p -o "no-audio loop hwdec=vaapi vaapi-device=/dev/dri/renderD128 vo=gpu-next" HDMI-A-1 ~/wallpaper/videos/SekiroWaterfall.mp4]])
end)
