{ config, pkgs, ... }:

{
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
          /* === Базовые цвета Matugen === */
          red:                         {{colors.error.default.hex}};
          blue:                        {{colors.secondary.default.hex}};
          lightfg:                     {{colors.primary.default.hex}};
          lightbg:                     {{colors.surface_variant.default.hex}};
          background:                  {{colors.background.default.hex}};
          foreground:                  {{colors.on_background.default.hex}};

          /* === Контрастные цвета для выделения === */
          selected-normal-foreground:  {{colors.on_primary.default.hex}};
          selected-active-foreground:  {{colors.on_secondary.default.hex}};
          selected-urgent-foreground:  {{colors.on_error.default.hex}};

          /* === Стандартные привязки Rofi === */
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
  };
}
