#!/usr/bin/env bash
# setwall.sh — set the wallpaper AND recolour the whole desktop from it.
#   setwall.sh /path/to/image.jpg   use this image
#   setwall.sh --random             random image from ~/Pictures/Wallpapers
#   setwall.sh --restore            re-apply the last one (run this at login)
set -euo pipefail
export PATH="$PATH:$HOME/.cargo/bin"

# Debug logging to catch environment issues
LOG=/tmp/setwall_debug.log
[ "$(stat -c%s "$LOG" 2>/dev/null || echo 0)" -gt 100000 ] && : > "$LOG"
exec >> "$LOG" 2>&1
echo "--- RUN AT $(date) ---"
echo "Arguments received: $*"
echo "HYPRLAND_INSTANCE_SIGNATURE: ${HYPRLAND_INSTANCE_SIGNATURE:-NOT_SET}"

WALL_DIR="$HOME/Pictures/Wallpapers"
STATE="$HOME/.cache/current_wallpaper"
mkdir -p "$(dirname "$STATE")"

random_wall() {
    find "$WALL_DIR" -type f \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' \
        -o -iname '*.gif' -o -iname '*.mp4' -o -iname '*.webm' -o -iname '*.mkv' -o -iname '*.mov' \) | shuf -n 1
}

# Light or dark, remembered between runs
MODE_FILE="$HOME/.config/island-shell/mode"
mkdir -p "$(dirname "$MODE_FILE")"
mode=$(cat "$MODE_FILE" 2>/dev/null || echo dark)

case "${1:-}" in
    --toggle-mode)
        [[ "$mode" == dark ]] && mode=light || mode=dark
        echo "$mode" > "$MODE_FILE"
        wall=$(cat "$STATE" 2>/dev/null || true); [[ -n "$wall" ]] || wall=$(random_wall) ;;
    --restore)
        sleep 1   # give the login session a moment
        wall=$(cat "$STATE" 2>/dev/null || true); [[ -n "$wall" ]] || wall=$(random_wall) ;;
    --random|"") wall=$(random_wall) ;;
    *) wall="$1" ;;
esac

[[ -f "$wall" ]] || { echo "No wallpaper found: '$wall'" >&2; exit 1; }
echo "$wall" > "$STATE"

# 1. Show the wallpaper. mpvpaper plays videos, GIFs and stills alike.
if command -v mpvpaper >/dev/null; then
    pkill -x hyprpaper || true
    pkill -x mpvpaper || true
    mpvpaper -f -o "no-audio loop image-display-duration=inf hwdec=auto panscan=1.0" '*' "$wall" \
        || echo "warning: mpvpaper failed" >&2
else
    hyprctl hyprpaper wallpaper ",$wall" >/dev/null 2>&1 \
        || echo "warning: mpvpaper not installed and hyprpaper call failed" >&2
fi

# Colours come from a still, so grab one frame from videos and GIFs
case "${wall,,}" in
    *.mp4|*.webm|*.mkv|*.mov|*.gif)
        frame="$HOME/.cache/wallframes/$(basename "$wall").jpg"
        mkdir -p "$(dirname "$frame")"
        [[ -s "$frame" ]] || ffmpeg -loglevel error -y -i "$wall" -frames:v 1 -vf scale=960:-2 "$frame"
        wall="$frame" ;;
esac

# 2. Recolour everything from it
#    Grey wallpapers get a monochrome scheme (matugen would otherwise fall back to its default blue seed).
#    Colourful ones get a scheme that spreads hues across primary/secondary/tertiary.
sat=$(magick "$wall" -resize 64x64 -colorspace HSB -channel G -separate +channel \
      -format '%[fx:mean]' info: 2>/dev/null) || sat=1

if awk "BEGIN { exit !($sat < 0.08) }"; then
    scheme="scheme-monochrome"
else
    scheme="scheme-content"
fi
echo "saturation=$sat scheme=$scheme"

gsettings set org.gnome.desktop.interface color-scheme "prefer-$mode" 2>/dev/null || true
[[ "$mode" == dark ]] && gtk=Adwaita-dark || gtk=Adwaita
gsettings set org.gnome.desktop.interface gtk-theme "$gtk" 2>/dev/null || true
matugen image "$wall" -m "$mode" -t "$scheme" --prefer saturation \
    || echo "warning: matugen exited with an error (see above), continuing" >&2
# 3. Recolour the folder icons to match
"$HOME/.config/scripts/recolor-icons.sh" "$(cat "$HOME/.cache/accent_color")" \
    || echo "warning: recolor-icons failed" >&2

# Sync colors to global cache for SDDM access
if [ -f "$HOME/.cache/wal/colors.json" ]; then
    cp -f "$HOME/.cache/wal/colors.json" /var/cache/wal/colors.json 2>/dev/null || true
    chmod 644 /var/cache/wal/colors.json 2>/dev/null || true
fi

# Thunar only reads its CSS at launch, so drop the daemon and let it restart with the new colours
pkill -xi thunar 2>/dev/null || true

# File dialogs (Zed, Firefox, uploads) are drawn by this portal, which also only reads its CSS at launch
systemctl --user restart xdg-desktop-portal-gtk 2>/dev/null || true
