#!/usr/bin/env bash

WALL_DIR="$HOME/walls/"
ROFI_CMD="rofi"

# === 1. Выбор обоев ===
MENU_ITEMS=""
for img in "$WALL_DIR"/*.{jpg,jpeg,png,webp}; do
  if [ -f "$img" ]; then
    basename=$(basename "$img")
    MENU_ITEMS+="${basename}\0icon\x1f${img}\n"
  fi
done

CHOICE=$(echo -en "$MENU_ITEMS" | $ROFI_CMD -dmenu \
  -show-icons \
  -p "Сменить обои" \
  -theme-str '
        window { width: 850px; }
        listview { columns: 5; lines: 2; fixed-columns: true; spacing: 12px; padding: 12px; fixed-height: true;}
        element { orientation: vertical; spacing: 4px; padding: 8px 6px; }
        element-icon { size: 110px; squared: true; horizontal-align: 0.5; }
        element-text { horizontal-align: 0.5; vertical-align: 0.5; font: "Inter 12"; }
    ')

[ -z "$CHOICE" ] && exit 0

FULL_PATH="$WALL_DIR/$CHOICE"

mkdir -p "$HOME/.config/quickshell"
echo "$FULL_PATH" > "$HOME/.config/quickshell/wallpaper"
awww img "$FULL_PATH" --transition-type wave

# === 2. Параллельная генерация предпросмотров схем ===
schemes=(
  "Tonal Spot|scheme-tonal-spot"
  "Content|scheme-content"
  "Expressive|scheme-expressive"
  "Fidelity|scheme-fidelity"
  "Fruit Salad|scheme-fruit-salad"
  "Monochrome|scheme-monochrome"
  "Neutral|scheme-neutral"
  "Rainbow|scheme-rainbow"
)

tmpdir=$(mktemp -d)
trap 'rm -rf "$tmpdir"' EXIT

for i in "${!schemes[@]}"; do
  entry="${schemes[$i]}"
  flag="${entry#*|}"
  (
    json=$(matugen image "$FULL_PATH" --type "$flag" --dry-run --json hex --source-color-index 0 --quiet 2>/dev/null)
    if [ -n "$json" ]; then
      echo "$json" | jq -r '[.colors.primary.default.color, .colors.secondary.default.color, .colors.tertiary.default.color, .colors.error.default.color] | @tsv' > "$tmpdir/$i.colors" 2>/dev/null || true
    fi
  ) &
done
wait

rows=()
for i in "${!schemes[@]}"; do
  name="${schemes[$i]%%|*}"
  if [ -f "$tmpdir/$i.colors" ]; then
    IFS=$'\t' read -r c1 c2 c3 c4 < "$tmpdir/$i.colors"
    swatches="<span foreground='${c1}'>●</span> <span foreground='${c2}'>●</span> <span foreground='${c3}'>●</span> <span foreground='${c4}'>●</span>"
  else
    swatches="<span foreground='#89b4fa'>●</span> <span foreground='#a6e3a1'>●</span> <span foreground='#f9e2af'>●</span> <span foreground='#f38ba8'>●</span>"
  fi
  rows+=("${swatches}  ${name}")
done

IDX=$(printf '%s\n' "${rows[@]}" | $ROFI_CMD -dmenu \
  -i \
  -p "Схема Material You" \
  -markup-rows \
  -format i \
  -selected-row 0 \
  -theme-str '
        window { width: 480px; }
        listview { lines: 10; }
    ')

[ -z "$IDX" ] && exit 0

SCHEME_NAME="${schemes[$IDX]%%|*}"
SCHEME_FLAG="${schemes[$IDX]#*|}"

# === 3. Применяем Matugen без интерактива ===
matugen image "$FULL_PATH" --type "$SCHEME_FLAG" --source-color-index 0 --quiet >/dev/null 2>&1 &
notify-send "Matugen" "Схема: $SCHEME_NAME"
