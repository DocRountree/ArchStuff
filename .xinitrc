# Set dimensions and refresh rate
xrandr --output HDMI-0 --mode 3440x1440 --rate 100.00

# Dark theme everywhere, matching dwm: GTK reads ~/.config/gtk-{3,4}.0 (Greenleaf-Dark),
# sites/apps get "prefer dark" from gsettings via the portal, Qt borrows GTK's colours.
export QT_QPA_PLATFORMTHEME=gtk3
export XCURSOR_THEME=breeze_cursors XCURSOR_SIZE=24
xrdb -merge ~/.Xresources       # Xcursor.theme: Breeze for programs that miss the env vars
xsetroot -cursor_name left_ptr   # Breeze arrow on the desktop too

# Fix xdg-desktop-portal-gtk "cannot open display" error
if [ -n "$DISPLAY" ]; then
    systemctl --user import-environment DISPLAY XAUTHORITY QT_QPA_PLATFORMTHEME XCURSOR_THEME XCURSOR_SIZE
    dbus-update-activation-environment --systemd DISPLAY XAUTHORITY QT_QPA_PLATFORMTHEME XCURSOR_THEME XCURSOR_SIZE
fi

# Run dwm bar scripts
dwmblocks &   # status bar (blocks: ~/.local/bin/sb-*, config: ~/dwmblocks/config.h)

# Set background image
~/.slideshow.sh &

# Run programs
sxhkd &
xscreensaver &
picom &
udiskie --automount --smart-tray --no-notify &   # automount USB drives under /run/media/doc/<label>; tray icon to eject
systemctl --user restart redshift.service   # evening colours (~/.config/redshift/redshift.conf; edits apply on save)
gnome-keyring &
gnome-keyring-daemon &
(sleep 5; signal-desktop --start-in-tray) &   # after dwm, so its system tray exists

# Run dwm
exec dwm

