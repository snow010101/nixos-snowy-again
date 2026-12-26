#!/usr/bin/env bash
set -euo pipefail

choice=$(printf '\U000f033e\n\U000f05fd\n\U000f04b2\n\U000f0453\n\U000f0425\n' \
  | rofi -dmenu -p "Питание" -theme-str '
    window {
        width: 400px;
        padding: 8px;
        children: [ listview ];
        location: north;
        anchor: north;
        y-offset: 160px;
        border-radius: 22px;
    }
    listview {
        columns: 5;
        lines: 1;
        fixed-height: false;
        scrollbar: false;
        padding: 0;
        margin: 0;
        spacing: 0;
    }
    element {
        children: [ element-text ];
        orientation: vertical;
        padding: 14px 0;
        margin: 0 3px;
        spacing: 0;
        border-radius: 14px;
    }
    element-icon { enabled: false; size: 0; }
    element-text {
        font: "JetBrainsMono Nerd Font Propo 22";
        horizontal-align: 0.5;
        vertical-align: 0.5;
    }
')

[ -z "$choice" ] && exit 0
case "$choice" in
  $'\U000f033e') loginctl lock-session ;;
  $'\U000f05fd') loginctl terminate-session "" ;;
  $'\U000f04b2') loginctl suspend ;;
  $'\U000f0453') loginctl reboot ;;
  $'\U000f0425') loginctl poweroff ;;
esac
