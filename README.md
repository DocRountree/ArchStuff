# ArchStuff
Configuration files and scripts for my personalised Arch Linux experience

I doubt these files will be of any use to anybody except me, but I'm making them public anyway.

Files for suckless utilities fall under the respective licenses for those utilities; the rest of the repo is in the public domain per the Creative Commons Zero license.

## Greenleaf

`greenleaf/` turns this setup into **Greenleaf**, a dwm-flavored Arch spin with a Calamares
installer. Design decisions live in [greenleaf/docs/decisions.md](greenleaf/docs/decisions.md).

| Path | What it is |
| --- | --- |
| `greenleaf/packages/` | PKGBUILDs for dwm, st, dmenu, the dwmblocks status bar and `greenleaf-base`, plus `aur.list` |
| `greenleaf/profile/` | archiso profile overrides (packages, boot menus, live-only files) |
| `greenleaf/wallpapers/` | Curated wallpapers shipped with the distro |
| `greenleaf/tools/` | `build-repo.sh`, `build-iso.sh`, `check-secrets.sh` |

Build:

```bash
sudo pacman -S --needed archiso base-devel git qemu-desktop
greenleaf/tools/build-repo.sh        # as your user: builds the local [greenleaf] repo
sudo greenleaf/tools/build-iso.sh    # builds the ISO into greenleaf/build/out/
run_archiso -u -i greenleaf/build/out/greenleaf-*.iso
```

## Look and feel (this machine)

| File | Installed as | What it does |
| --- | --- | --- |
| `.config/gtk-3.0/settings.ini`, `.config/gtk-4.0/settings.ini` | same path in `~` | GTK apps use the dark `Greenleaf-Dark` theme and Breeze cursors |
| `.config/gtk-4.0/gtk.css` | same path in `~` | libadwaita (GTK 4) apps in the same dwm greens |
| `greenleaf/packages/greenleaf-base/Greenleaf-Dark/` | `~/.local/share/themes/Greenleaf-Dark/` | The GTK 3 theme, made by `greenleaf/tools/make-gtk-theme.py` |
| `.icons/default/index.theme`, `.Xresources` | same path in `~` | Breeze cursors for plain X programs (`.xinitrc` loads `.Xresources` with `xrdb`) |
| `.config/picom/picom.conf` | same path in `~` | picom on the glx backend with a frosted-glass blur behind Firefox, so see-through pages stay readable over the slideshow |
| `firefox/user.js`, `firefox/userChrome.css` | Firefox profile folder (`userChrome.css` in its `chrome/`) | See-through Firefox for Zen Internet, and websites told to prefer dark |

Also: `sudo pacman -S breeze-cursors`, and once per user
`gsettings set org.gnome.desktop.interface color-scheme prefer-dark` (plus `gtk-theme Greenleaf-Dark`,
`cursor-theme breeze_cursors`), which the portal passes on to Firefox and other apps. `.xinitrc`
sets `QT_QPA_PLATFORMTHEME=gtk3` so Qt apps follow GTK.
