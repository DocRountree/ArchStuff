System files (outside the home folder)

| File | Installed as | What it does |
| --- | --- | --- |
| `nftables.conf` | `/etc/nftables.conf` | Firewall: blocks incoming connections except replies, ping and Transmission's peer port (51413). `systemctl enable --now nftables` |
| `nethogs-caps.hook` | `/etc/pacman.d/hooks/` | After nethogs installs or upgrades, gives it `cap_net_admin,cap_net_raw` so the bar's network popup can show traffic per program without sudo (it counts traffic, never reads it) |
| `earlyoom` | `/etc/default/earlyoom` | earlyoom settings: when RAM and swap are nearly full, kill the biggest process (compilers first), never Xorg/dwm/audio. `systemctl enable --now earlyoom` |
| `blacklist-ucsi_ccg.conf` | `/etc/modprobe.d/` | Stops the RTX card's unused USB-C controller driver logging i2c errors at boot |
| `makepkg-local.conf` | `/etc/makepkg.conf.d/local.conf` | makepkg builds with every core and makes no `-debug` packages |
| `held-updates.conf` | `/etc/pacman.d/held-updates.conf` | Kernel and NVIDIA packages that `pacman -Syu`/`yay` skip: a running kernel and its GPU driver can't be swapped live, and installing them early breaks new GPU programs until a reboot. Needs `Include = /etc/pacman.d/held-updates.conf` added under `[options]` in `/etc/pacman.conf` |
| `held-updates` | `/usr/local/bin/held-updates` | Installs those held updates (`held-updates --list` shows what's waiting) |
| `held-updates.service` | `/etc/systemd/system/` | Runs `held-updates` while shutting down or rebooting, before the network and `/boot` go away, so the new kernel and driver start together on the next boot. `systemctl enable --now held-updates` |
| `held-updates.hook` | `/etc/pacman.d/hooks/zz-held-updates.hook` | After each upgrade, prints which kernel/driver updates are waiting for shutdown |
| `fstab-sda.txt` | appended to `/etc/fstab` | Mounts the 1 TB disk: old Windows NTFS partition at `/mnt/windows`, backup partition at `/mnt/backup` |
| (one line) | `/etc/default/grub` | `GRUB_TIMEOUT=1` instead of 5: the menu still shows for a second. Apply with `grub-mkconfig -o /boot/grub/grub.cfg` |
| (package) | `pacman-contrib` | `systemctl enable --now paccache.timer`: weekly, keeps the last 3 versions of each package in the pacman cache |

Backups: `scripts/backup` + `systemd-user/backup.{service,timer}` (in `~/.config/systemd/user/`,
`systemctl --user enable --now backup.timer`) snapshot the home folder daily to
`/mnt/backup/home/YYYY-MM-DD`.
