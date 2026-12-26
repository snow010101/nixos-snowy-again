{ config, pkgs, ... }:

{
  programs.rofi = {
    enable = true;
    package = pkgs.rofi;
    modes = [ "drun" "run" "window" "ssh" ];
    font = "Inter 12";
    terminal = "${pkgs.kitty}/bin/kitty";
    extraConfig = {
      show-icons = true;
      drun-display-format = "{name}";
      display-drun = "  Apps ";
      display-run = "  Run ";
      display-window = "  Window ";
    };
    theme = "~/.config/rofi/theme.rasi";
  };

  xdg.configFile."rofi/theme.rasi".text = ''
    @import "~/.config/rofi/colors.rasi"

    * {
        padding: 1px;
        cursor: pointer;
        spacing: 5px;
        border: 0;
    }
    element {
        padding:       8px 12px;
        spacing:       12px;
        border-radius: 10px;
    }
    element normal.normal {
        background-color: transparent;
        text-color:       var(normal-foreground);
    }
    element normal.urgent {
        background-color: transparent;
        text-color:       var(urgent-foreground);
    }
    element normal.active {
        background-color: transparent;
        text-color:       var(active-foreground);
    }
    element selected.normal {
        background-color: var(selected-normal-background);
        text-color:       var(selected-normal-foreground);
    }
    element selected.urgent {
        background-color: var(selected-urgent-background);
        text-color:       var(selected-urgent-foreground);
    }
    element selected.active {
        background-color: var(selected-active-background);
        text-color:       var(selected-active-foreground);
    }
    element alternate.normal {
        background-color: transparent;
        text-color:       var(normal-foreground);
    }
    element alternate.urgent {
        background-color: transparent;
        text-color:       var(alternate-urgent-foreground);
    }
    element alternate.active {
        background-color: transparent;
        text-color:       var(alternate-active-foreground);
    }
    element-text {
        background-color: transparent;
        cursor:           inherit;
        highlight:        inherit;
        text-color:       inherit;
    }
    element-icon {
        background-color: transparent;
        size:             1.35em;
        cursor:           inherit;
        text-color:       inherit;
    }
    window {
        padding:          12px;
        background-color: #000000;
        border:           1px solid;
        border-radius:    22px;
        border-color:     #000000;
    }
    mainbox {
        background-color: transparent;
        padding:          0;
        spacing:          8px;
        border:           0;
    }
    message {
        padding:      1px;
        border-color: var(separatorcolor);
        border:       2px dash 0px 0px;
    }
    textbox {
        text-color: var(foreground);
    }
    listview {
        background-color: transparent;
        padding:          4px 0px 0px;
        scrollbar:        false;
        spacing:          4px;
        lines:            8;
        fixed-height:     false;
        border:           0px;
    }
    sidebar {
        border-color: var(separatorcolor);
        border:       2px dash 0px 0px;
    }
    button {
        cursor:        pointer;
        spacing:       0;
        padding:       4px 8px;
        border-radius: 10px;
        text-color:    var(normal-foreground);
    }
    button selected {
        background-color: var(selected-normal-background);
        text-color:       var(selected-normal-foreground);
    }
    num-filtered-rows {
        expand:     false;
        text-color: Gray;
    }
    num-rows {
        expand:     false;
        text-color: Gray;
    }
    textbox-num-sep {
        expand:     false;
        str:        "/";
        text-color: Gray;
    }
    inputbar {
        padding:          10px 14px;
        spacing:          10px;
        border-radius:    12px;
        background-color: #ffffff0f;
        text-color:       #f5f5f7;
        children:         [ "prompt", "entry" ];
    }
    overlay {
        padding:          0px 0.2000em;
        background-color: var(normal-foreground);
        foreground-color: var(normal-background);
        margin:           0px 0.2000em;
        text-color:       var(normal-background);
    }
    case-indicator {
        spacing:    0;
        text-color: var(normal-foreground);
    }
    entry {
        background-color:  transparent;
        text-color:        var(normal-foreground);
        cursor:            text;
        spacing:           0;
        placeholder-color: Gray;
        placeholder:       "Найдётся всё!";
    }
    prompt {
        background-color: transparent;
        text-color:       #8e8e93;
    }
    textbox-prompt-colon {
        margin:     0px 0.3000em 0.0000em 0.0000em;
        expand:     false;
        str:        ":";
        text-color: inherit;
    }
  '';
}
