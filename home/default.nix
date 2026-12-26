{ config, pkgs, inputs, ... }:

{
  imports = [
    inputs.mango.hmModules.mango
    ./mango.nix
    ./quickshell.nix
    ./matugen.nix
    ./rofi.nix
  ];

  home.username = "snowflake";
  home.homeDirectory = "/home/snowflake";
  home.stateVersion = "26.11";
  dconf.enable = false;

  programs.home-manager.enable = true;
  programs.mpv.enable = true;
  programs.obs-studio = {
    enable = true;
    # Если нужна поддержка NVIDIA NVENC, раскомментируйте строку ниже:
    # package = (pkgs.obs-studio.override { cudaSupport = true; });
    plugins = with pkgs.obs-studio-plugins; [
      wlrobs
      obs-pipewire-audio-capture
    ];
  };

  home.packages = with pkgs; [
    # Темы и иконки
    adw-gtk3
    papirus-icon-theme # они уродливы но дипсик считал что для меня так будет лучше так что ну сойдёт

    # Matugen и обои
    matugen
    imagemagick
    awww
    jq
    #  я не знаю что тут писать типа изображения 😍
    loupe
    # Музыка
    kew
    # Терминал и лаунчеры
    kitty
    rofi
    yazi #зачем?
    #100% gamer... EAT. GAME. SLEep repeat!
    osu-lazer-bin
    # Скриншоты и буфер
    grim
    slurp
    wl-clipboard
    wtype
    # шрИФТЫ
    nerd-fonts.jetbrains-mono
    inter
    noto-fonts-color-emoji
    #obs
    #obs-nvenc
    # Система и медиа
    #swaylock самый отвратительный локер меня вырывает от его вида потом hyprlochek сделаю
    #wlogout чта эту хрень дипсиковая мне вставила
    brightnessctl
    playerctl
  ];

  # ── Qt / Qt6ct ──
  qt = {
    enable = true;
    platformTheme.name = "qt6ct";
    style.name = "breeze";
  };

  xdg.configFile."qt6ct/qt6ct.conf".text = ''
    [Appearance]
    color_scheme_path=~/.config/qt6ct/colors/matugen.conf
    custom_palette=true
    style=Breeze
  '';

  # ── KDE / Dolphin ──
  xdg.configFile."kdeglobals".text = ''
    [General]
    ColorScheme=Matugen

    [UiSettings]
    ColorScheme=Matugen

    [Icons]
    Theme=Papirus-Dark
  '';

  # ── GTK 3 / 4 ──
  gtk = {
    enable = true;
    colorScheme = "dark";
    theme = {
      name = "adw-gtk3-dark";
      package = pkgs.adw-gtk3;
    };
    iconTheme = {
      name = "Papirus-Dark";
      package = pkgs.papirus-icon-theme;
    };
    gtk3.extraCss = ''
      @import url("colors.css");
    '';
    gtk4.extraCss = ''
      @import url("colors.css");
    '';
  };

  # ── Dolphin по умолчанию для папок ──
  xdg.mimeApps = {
    enable = true;
    defaultApplications = {
      "inode/directory" = [ "org.kde.dolphin.desktop" ];
    };
  };

  # ── Иконки GTK для Flatpak/порталов (на всякий случай) ──
  dconf.settings = {
    "org/gnome/desktop/interface" = {
      color-scheme = "prefer-dark";
      gtk-theme = "adw-gtk3-dark";
      icon-theme = "Papirus-Dark";
    };
  };
}

