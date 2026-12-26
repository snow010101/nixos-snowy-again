{ ... }:

{
  wayland.windowManager.mango = {
    enable = true;
    systemd.enable = true;

    autostart_sh = ''
      quickshell &
      awww-daemon &
    '';

    settings = {
      monitor_rule = "name:DP-1,width:1920,height:1080,refresh:165,x:0,y:0,scale:1";
      animations = 1;
      layer_animations = 1;
      #blur = 1;
      #blur_layer = 1;
      #blur_optimized = 1;
      xkb_rules_layout = "us,ru";
      xkb_rules_options = "grp:win_space_toggle";
      source_optional = "~/.config/mango/colors.conf";
      bind = [
        #модзи фодзи
        "SUPER,period,spawn,qs ipc call emoji toggle"
        "SUPER,v,spawn,qs ipc call clip toggle"
        # ── Основные и приложения ──
        "SUPER,r,reload_config"
        "SUPER,t,spawn,kitty"
        "SUPER,Return,spawn,kitty"
        "SUPER,space,spawn,fuzzel"
        "SUPER,b,spawn,helium-browser"
        "SUPER,Tab,toggleworkspaceoverview,all"
        "SUPER,e,spawn,nautilus"
        "SUPER,q,killclient"
        "SUPER+SHIFT,e,quit"
        "Alt,space,spawn,rofi -show drun"
        "CTRL+SUPER,t,spawn,$HOME/.config/mango/scripts/wallpaper-selector.sh"

        # ── Dynamic Island на зажатый SUPER ──

        # ── Навигация по окнам ──
        "SUPER,Left,focusdir,left"
        "SUPER,Right,focusdir,right"
        "SUPER,Up,focusdir,up"
        "SUPER,Down,focusdir,down"
        "SUPER+SHIFT,Tab,focusstack,next"

        # ── Перемещение окон ──
        "SUPER+SHIFT,Left,exchange_client,left"
        "SUPER+SHIFT,Right,exchange_client,right"
        "SUPER+SHIFT,Up,exchange_client,up"
        "SUPER+SHIFT,Down,exchange_client,down"

        # ── Состояние окна ──
        "SUPER,f,togglefullscreen"
        "SUPER+SHIFT,f,togglefakefullscreen"
        "SUPER,m,togglemaximizescreen"
        "SUPER+ALT,space,togglefloating"
        "SUPER,g,toggleglobal"

        # ── Воркспейсы (теги) 1-9 ──
        "SUPER,1,view,1,0"
        "SUPER,2,view,2,0"
        "SUPER,3,view,3,0"
        "SUPER,4,view,4,0"
        "SUPER,5,view,5,0"
        "SUPER,6,view,6,0"
        "SUPER,7,view,7,0"
        "SUPER,8,view,8,0"
        "SUPER,9,view,9,0"
        "SUPER+SHIFT,1,tag,1,0"
        "SUPER+SHIFT,2,tag,2,0"
        "SUPER+SHIFT,3,tag,3,0"
        "SUPER+SHIFT,4,tag,4,0"
        "SUPER+SHIFT,5,tag,5,0"
        "SUPER+SHIFT,6,tag,6,0"
        "SUPER+SHIFT,7,tag,7,0"
        "SUPER+SHIFT,8,tag,8,0"
        "SUPER+SHIFT,9,tag,9,0"
        "SUPER+ALT,Left,viewtoleft,0"
        "SUPER+ALT,Right,viewtoright,0"
        "SUPER+CTRL,Left,tagtoleft,0"
        "SUPER+CTRL,Right,tagtoright,0"

        # ── Scratchpad ──
        "SUPER,s,toggle_scratchpad"

        # ── Медиа-клавиши ──
        "NONE,XF86AudioRaiseVolume,spawn,wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%+"
        "NONE,XF86AudioLowerVolume,spawn,wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"
        "NONE,XF86AudioMute,spawn,wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"
        "NONE,XF86MonBrightnessUp,spawn,brightnessctl set +5%"
        "NONE,XF86MonBrightnessDown,spawn,brightnessctl set 5%-"
        "NONE,XF86AudioPlay,spawn,playerctl play-pause"
        "NONE,XF86AudioNext,spawn,playerctl next"
        "NONE,XF86AudioPrev,spawn,playerctl previous"

        # ── Скриншоты ──
        "NONE,Print,spawn,$HOME/.config/mango/scripts/screenshot-full.sh"
        "SUPER+SHIFT,a,spawn,$HOME/.config/mango/scripts/screenshot-area.sh"

        # ── Система ──
        "SUPER+SHIFT,l,spawn,swaylock"
        "SUPER+SHIFT,p,spawn,$HOME/.config/mango/scripts/powermenu.sh"
        "SUPER+ALT,l,spawn,$HOME/.config/mango/scripts/suspend.sh"
      ];
    };
  };

  xdg.configFile = {
    "mango/scripts/island-expand.sh" = {
      source = ./scripts/island-expand.sh;
      executable = true;
    };
    "mango/scripts/island-collapse.sh" = {
      source = ./scripts/island-collapse.sh;
      executable = true;
    };
    "mango/scripts/wallpaper-selector.sh" = {
      source = ./scripts/wallpaper-selector.sh;
      executable = true;
    };
    "mango/scripts/screenshot-full.sh" = {
      source = ./scripts/screenshot-full.sh;
      executable = true;
    };
    "mango/scripts/screenshot-area.sh" = {
      source = ./scripts/screenshot-area.sh;
      executable = true;
    };
    "mango/scripts/suspend.sh" = {
      source = ./scripts/suspend.sh;
      executable = true;
    };
    "mango/scripts/powermenu.sh" = {
      source = ./scripts/powermenu.sh;
      executable = true;
    };
  };
}
