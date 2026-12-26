{ config, pkgs, ... }:

{
  # ── GTK / Adwaita ──
  # 1. В блоке gtk оставляем импорт colors.css (Home Manager создаст gtk.css -> /nix/store/...)
  gtk = {
    enable = true;
    colorScheme = "dark";
    theme = { name = "adw-gtk3-dark"; package = pkgs.adw-gtk3; };
    iconTheme = { name = "Papirus-Dark"; package = pkgs.papirus-icon-theme; };
    cursorTheme = { name = "Bibata-Modern-Classic"; package = pkgs.bibata-cursors; size = 24; };
    gtk3.extraConfig.gtk-application-prefer-dark-theme = 1;
    gtk4.extraConfig.gtk-application-prefer-dark-theme = 1;
    gtk3.extraCss = ''@import url("colors.css");'';
    gtk4.extraCss = ''@import url("colors.css");'';
  };


  dconf.settings."org/gnome/desktop/interface" = {
    color-scheme = "prefer-dark";
    gtk-theme = "adw-gtk3-dark";
    icon-theme = "Papirus-Dark";
    cursor-theme = "Bibata-Modern-Classic";
  };

  # ── Qt / KDE ──
  # qt6ct красит Qt6; для Qt5-приложений запускай с QT_QPA_PLATFORMTHEME=qt5ct
  # (или поменяй значение ниже на "qt5ct", если у тебя в основном Qt5).
  home.sessionVariables.QT_QPA_PLATFORMTHEME = "qt6ct";

  home.packages = with pkgs; [
    adw-gtk3
    papirus-icon-theme
    bibata-cursors
    qt6Packages.qt6ct
    libsForQt5.qt5ct
  ];

  xdg.configFile = {
    "matugen/config.toml".text = ''
      [config]
      backend = "matugen"
      palette = "vibrant"

      [templates.mango]
      input_path = '~/.config/matugen/templates/mango-colors.conf'
      output_path = '~/.config/mango/colors.conf'
      post_hook = 'mmsg dispatch reload_config'

      [templates.quickshell]
      input_path = '~/.config/matugen/templates/quickshell-colors.json'
      output_path = '~/.cache/quickshell/theme.json'

      [templates.rofi]
      input_path = '~/.config/matugen/templates/rofi-colors.rasi'
      output_path = '~/.config/rofi/colors.rasi'

      [templates.gtk3]
      input_path = '~/.config/matugen/templates/gtk-colors.css'
      output_path = '~/.config/gtk-3.0/colors.css'

      [templates.gtk4]
      input_path = '~/.config/matugen/templates/gtk-colors.css'
      output_path = '~/.config/gtk-4.0/colors.css'

      [templates.kdeglobals]
      input_path = '~/.config/matugen/templates/kdeglobals'
      output_path = '~/.config/kdeglobals'
    '';

    "matugen/templates/mango-colors.conf".text = ''
      # Сгенерировано Matugen
      border_color = "0x{{colors.primary.default.hex_stripped}}ff"
      focus_color = "0x{{colors.secondary.default.hex_stripped}}ff"
      urgent_color = "0x{{colors.error.default.hex_stripped}}ff"
    '';

    "matugen/templates/quickshell-colors.json".text = ''
      {
        "primary": "{{colors.primary.default.hex}}",
        "onPrimary": "{{colors.on_primary.default.hex}}",
        "surface": "{{colors.surface.default.hex}}",
        "onSurface": "{{colors.on_surface.default.hex}}",
        "secondary": "{{colors.secondary.default.hex}}",
        "background": "{{colors.background.default.hex}}",
        "error": "{{colors.error.default.hex}}"
      }
    '';

    "matugen/templates/rofi-colors.rasi".text = ''
      * {
          red:                         {{colors.error.default.hex}};
          blue:                        {{colors.secondary.default.hex}};
          lightfg:                     {{colors.primary.default.hex}};
          lightbg:                     {{colors.surface_variant.default.hex}};
          background:                  {{colors.background.default.hex}};
          foreground:                  {{colors.on_background.default.hex}};
          selected-normal-foreground:  {{colors.on_primary.default.hex}};
          selected-active-foreground:  {{colors.on_secondary.default.hex}};
          selected-urgent-foreground:  {{colors.on_error.default.hex}};
          separatorcolor:              var(foreground);
          urgent-foreground:           var(red);
          alternate-urgent-background: var(lightbg);
          background-color:            transparent;
          border-color:                var(foreground);
          normal-background:           var(background);
          selected-urgent-background:  var(red);
          alternate-active-background: var(lightbg);
          spacing:                     2;
          alternate-normal-foreground: var(foreground);
          urgent-background:           var(background);
          active-foreground:           var(blue);
          selected-active-background:  var(blue);
          active-background:           var(background);
          selected-normal-background:  var(lightfg);
          alternate-normal-background: var(lightbg);
          normal-foreground:           var(foreground);
          alternate-urgent-foreground: var(red);
          alternate-active-foreground: var(blue);
      }
    '';

    # libadwaita (GTK4) + GTK3 named colors

    # 3. В шаблон gtk-colors.css добавляем :root для нового Nautilus (libadwaita)
    "matugen/templates/gtk-colors.css".text = ''
      /* Современный libadwaita (GTK 4.16+ / libadwaita 1.6+) */
      :root {
        --accent-color: {{colors.primary.default.hex}};
        --accent-bg-color: {{colors.primary.default.hex}};
        --accent-fg-color: {{colors.on_primary.default.hex}};
        --window-bg-color: {{colors.surface.default.hex}};
        --window-fg-color: {{colors.on_surface.default.hex}};
        --view-bg-color: {{colors.surface.default.hex}};
        --view-fg-color: {{colors.on_surface.default.hex}};
        --headerbar-bg-color: {{colors.surface.default.hex}};
        --headerbar-fg-color: {{colors.on_surface.default.hex}};
        --headerbar-border-color: {{colors.outline.default.hex}};
        --sidebar-bg-color: {{colors.surface_variant.default.hex}};
        --sidebar-fg-color: {{colors.on_surface_variant.default.hex}};
        --card-bg-color: {{colors.surface_variant.default.hex}};
        --card-fg-color: {{colors.on_surface_variant.default.hex}};
        --dialog-bg-color: {{colors.surface.default.hex}};
        --dialog-fg-color: {{colors.on_surface.default.hex}};
        --popover-bg-color: {{colors.surface_variant.default.hex}};
        --popover-fg-color: {{colors.on_surface_variant.default.hex}};
      }

      /* Классический GTK3 / старый libadwaita */
      @define-color accent_color {{colors.primary.default.hex}};
      @define-color accent_bg_color {{colors.primary.default.hex}};
      @define-color accent_fg_color {{colors.on_primary.default.hex}};
      @define-color window_bg_color {{colors.surface.default.hex}};
      @define-color window_fg_color {{colors.on_surface.default.hex}};
      @define-color view_bg_color {{colors.surface.default.hex}};
      @define-color view_fg_color {{colors.on_surface.default.hex}};
      @define-color headerbar_bg_color {{colors.surface.default.hex}};
      @define-color headerbar_fg_color {{colors.on_surface.default.hex}};
      @define-color headerbar_border_color {{colors.outline.default.hex}};
      @define-color sidebar_bg_color {{colors.surface_variant.default.hex}};
      @define-color sidebar_fg_color {{colors.on_surface_variant.default.hex}};
      @define-color card_bg_color {{colors.surface_variant.default.hex}};
      @define-color card_fg_color {{colors.on_surface_variant.default.hex}};
      @define-color dialog_bg_color {{colors.surface.default.hex}};
      @define-color dialog_fg_color {{colors.on_surface.default.hex}};
      @define-color popover_bg_color {{colors.surface_variant.default.hex}};
      @define-color popover_fg_color {{colors.on_surface_variant.default.hex}};
      @define-color shade_color rgba(0, 0, 0, 0.36);
      @define-color scrollbar_outline_color rgba(0, 0, 0, 0.5);

      /* GTK3 */
      @define-color theme_bg_color @window_bg_color;
      @define-color theme_fg_color @window_fg_color;
      @define-color theme_base_color @view_bg_color;
      @define-color theme_text_color @view_fg_color;
      @define-color theme_selected_bg_color @accent_bg_color;
      @define-color theme_selected_fg_color @accent_fg_color;
      @define-color insensitive_bg_color @window_bg_color;
      @define-color insensitive_fg_color @sidebar_fg_color;
      @define-color borders_color @headerbar_border_color;
      @define-color theme_unfocused_bg_color @window_bg_color;
      @define-color theme_unfocused_fg_color @window_fg_color;
    '';
    # KColorScheme для KDE/Qt (читается и kdeglobals-приложениями, и qtct)
    "matugen/templates/kdeglobals".text = ''
      [General]
      ColorScheme=Matugen
      Name=Matugen
      widgetStyle=Fusion

      [Icons]
      Theme=Papirus-Dark

      [KDE]
      SingleClick=false

      [Colors:Window]
      BackgroundNormal={{colors.surface.default.hex}}
      BackgroundAlternate={{colors.surface_variant.default.hex}}
      ForegroundNormal={{colors.on_surface.default.hex}}
      ForegroundInactive={{colors.on_surface_variant.default.hex}}
      ForegroundActive={{colors.primary.default.hex}}
      ForegroundLink={{colors.primary.default.hex}}
      ForegroundNegative={{colors.error.default.hex}}
      ForegroundNeutral={{colors.secondary.default.hex}}
      ForegroundPositive={{colors.secondary.default.hex}}
      DecorationFocus={{colors.primary.default.hex}}
      DecorationHover={{colors.primary.default.hex}}

      [Colors:View]
      BackgroundNormal={{colors.surface.default.hex}}
      BackgroundAlternate={{colors.surface_variant.default.hex}}
      ForegroundNormal={{colors.on_surface.default.hex}}
      ForegroundInactive={{colors.on_surface_variant.default.hex}}
      ForegroundActive={{colors.primary.default.hex}}
      ForegroundLink={{colors.primary.default.hex}}
      ForegroundNegative={{colors.error.default.hex}}
      ForegroundNeutral={{colors.secondary.default.hex}}
      ForegroundPositive={{colors.secondary.default.hex}}
      DecorationFocus={{colors.primary.default.hex}}
      DecorationHover={{colors.primary.default.hex}}

      [Colors:Button]
      BackgroundNormal={{colors.surface_variant.default.hex}}
      BackgroundAlternate={{colors.surface.default.hex}}
      ForegroundNormal={{colors.on_surface.default.hex}}
      ForegroundInactive={{colors.on_surface_variant.default.hex}}
      ForegroundActive={{colors.primary.default.hex}}
      ForegroundNegative={{colors.error.default.hex}}
      ForegroundNeutral={{colors.secondary.default.hex}}
      ForegroundPositive={{colors.secondary.default.hex}}
      DecorationFocus={{colors.primary.default.hex}}
      DecorationHover={{colors.primary.default.hex}}

      [Colors:Selection]
      BackgroundNormal={{colors.primary.default.hex}}
      BackgroundAlternate={{colors.primary.default.hex}}
      ForegroundNormal={{colors.on_primary.default.hex}}
      ForegroundInactive={{colors.on_primary.default.hex}}
      ForegroundActive={{colors.on_primary.default.hex}}
      ForegroundLink={{colors.on_primary.default.hex}}
      ForegroundNegative={{colors.on_error.default.hex}}
      ForegroundPositive={{colors.on_secondary.default.hex}}
      DecorationFocus={{colors.primary.default.hex}}
      DecorationHover={{colors.primary.default.hex}}

      [Colors:Tooltip]
      BackgroundNormal={{colors.surface_variant.default.hex}}
      ForegroundNormal={{colors.on_surface_variant.default.hex}}
      ForegroundInactive={{colors.on_surface_variant.default.hex}}
      ForegroundActive={{colors.primary.default.hex}}
      ForegroundNegative={{colors.error.default.hex}}
      ForegroundPositive={{colors.secondary.default.hex}}
      DecorationFocus={{colors.primary.default.hex}}
      DecorationHover={{colors.primary.default.hex}}

      [Colors:Complementary]
      BackgroundNormal={{colors.surface_variant.default.hex}}
      BackgroundAlternate={{colors.surface.default.hex}}
      ForegroundNormal={{colors.on_surface_variant.default.hex}}
      ForegroundInactive={{colors.on_surface_variant.default.hex}}
      ForegroundActive={{colors.primary.default.hex}}
      ForegroundNegative={{colors.error.default.hex}}
      ForegroundPositive={{colors.secondary.default.hex}}
      DecorationFocus={{colors.primary.default.hex}}
      DecorationHover={{colors.primary.default.hex}}

      [Colors:Header]
      BackgroundNormal={{colors.surface.default.hex}}
      BackgroundAlternate={{colors.surface_variant.default.hex}}
      ForegroundNormal={{colors.on_surface.default.hex}}
      ForegroundInactive={{colors.on_surface_variant.default.hex}}
      ForegroundActive={{colors.primary.default.hex}}
      ForegroundNegative={{colors.error.default.hex}}
      ForegroundPositive={{colors.secondary.default.hex}}
      DecorationFocus={{colors.primary.default.hex}}
      DecorationHover={{colors.primary.default.hex}}
    '';

    # qt6ct / qt5ct используют тот же kdeglobals как палитру
    "qt6ct/qt6ct.conf".text = ''
      [Appearance]
      color_scheme_path=${config.home.homeDirectory}/.config/kdeglobals
      custom_palette=true
      style=Fusion
      icon_theme=Papirus-Dark
      standard_dialogs=default

      [Fonts]
      general=Inter,11,-1,5,50,0,0,0,0,0
      fixed=JetBrainsMono Nerd Font,10,-1,5,50,0,0,0,0,0
    '';

    "qt5ct/qt5ct.conf".text = ''
      [Appearance]
      color_scheme_path=${config.home.homeDirectory}/.config/kdeglobals
      custom_palette=true
      style=Fusion
      icon_theme=Papirus-Dark
      standard_dialogs=default

      [Fonts]
      general=Inter,11,-1,5,50,0,0,0,0,0
      fixed=JetBrainsMono Nerd Font,10,-1,5,50,0,0,0,0,0
    '';
  };
}
