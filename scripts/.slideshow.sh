#!/bin/bash
# Wallpaper slideshow: every 30 s show the next image from ~/Pictures/slideshow, in a random
# order that goes through every image before any repeats.
# If wallcrop saved a crop of it (~/Pictures/slideshow_cropped/<same name>), show the crop instead.
# feh (via imlib2) cannot load images over 32767 px on a side; for those, show a screen-sized
# lossless PNG display copy cached in ~/.cache/slideshow/. Originals are never modified.
SRC=~/Pictures/slideshow
CROPS=~/Pictures/slideshow_cropped
CACHE=${XDG_CACHE_HOME:-$HOME/.cache}/slideshow
MAXDIM=32767

screen=$(xrandr --current 2>/dev/null | awk '/ connected/{for(i=1;i<=NF;i++) if($i ~ /^[0-9]+x[0-9]+\+/){split($i,a,"+"); print a[1]; exit}}')
SW=${screen%x*}; SH=${screen#*x}
[[ $SW =~ ^[0-9]+$ && $SH =~ ^[0-9]+$ ]] || { SW=3440; SH=1440; }

# Prints the path to show: the image itself, or a cached display copy if it is too big for feh.
displayable() {
    python3 -I - "$1" "$CACHE" "$SW" "$SH" "$MAXDIM" <<'PY'
import hashlib, math, os, sys
from PIL import Image, ImageOps
try:
    import pillow_jxl  # JPEG XL (python-pillow-jpegxl-plugin)
except ImportError:
    pass
Image.MAX_IMAGE_PIXELS = None
src, cache, sw, sh, maxdim = sys.argv[1], sys.argv[2], int(sys.argv[3]), int(sys.argv[4]), int(sys.argv[5])
im = Image.open(src)
w, h = im.size
if w <= maxdim and h <= maxdim:
    print(src); sys.exit()
st = os.stat(src)
key = hashlib.sha1(f"{os.path.realpath(src)}|{st.st_size}|{st.st_mtime_ns}|{sw}x{sh}".encode()).hexdigest()
out = os.path.join(cache, key + ".png")
if not os.path.exists(out):
    rot = (im.getexif().get(0x0112, 1) or 1) in (5, 6, 7, 8)
    dw, dh = (h, w) if rot else (w, h)
    s = max(sw / dw, sh / dh)                      # cover the screen, like feh --bg-fill
    tw, th = math.ceil(dw * s), math.ceil(dh * s)
    box = (th, tw) if rot else (tw, th)
    if im.format == "JPEG":
        im.draft("RGB", box)                       # decode at reduced scale: fast, little memory
    im = ImageOps.exif_transpose(im).convert("RGB")
    im = im.resize((tw, th), Image.LANCZOS)
    os.makedirs(cache, exist_ok=True)
    tmp = out + ".tmp"
    im.save(tmp, "PNG")
    os.replace(tmp, out)
print(out)
PY
}

# Each cycle shows every image once in random order; only then does a new shuffle start.
# The images already shown this cycle are kept in $CYCLE, so a restart or reboot carries on
# the same cycle. Images added mid-cycle join the rest of it; removed ones are just skipped.
CYCLE=$CACHE/cycle
declare -A shown=()
if [ -f "$CYCLE" ]; then
    while IFS= read -r -d '' f; do shown[$f]=1; done < "$CYCLE"
fi
last=

while true; do
    mapfile -d '' files < <(find "$SRC" -type f \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' \
        -o -iname '*.webp' -o -iname '*.bmp' -o -iname '*.tif' -o -iname '*.tiff' -o -iname '*.jxl' \) -print0)
    left=()
    for f in "${files[@]}"; do [ -z "${shown[$f]}" ] && left+=("$f"); done
    if (( ${#files[@]} && ! ${#left[@]} )); then
        # cycle done: start a new one, but not with the image that is on screen now
        shown=()
        for f in "${files[@]}"; do [[ $f != "$last" || ${#files[@]} -eq 1 ]] && left+=("$f"); done
    fi
    if (( ${#left[@]} )); then
        # a random image not yet shown this cycle (picking like this each time is the same as
        # walking one shuffled list, and keeps up with images being added or removed)
        pick=${left[$(shuf -i 0-$(( ${#left[@]} - 1 )) -n 1)]}
        shown[$pick]=1 last=$pick
        mkdir -p "$CACHE"
        printf '%s\0' "${!shown[@]}" > "$CYCLE.tmp" && mv "$CYCLE.tmp" "$CYCLE"
        crop="$CROPS/${pick##*/}"
        [ -f "$crop" ] && pick=$crop
        show=$(displayable "$pick") || show=$pick
        feh --bg-fill "$show"
    fi
    sleep 30
done
