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
  #dconf.enable = true;

  programs.home-manager.enable = true;
  programs.mpv.enable = true;
  programs.obs-studio = {
    enable = true;
    plugins = with pkgs.obs-studio-plugins; [
      wlrobs
      obs-pipewire-audio-capture
    ];
  };

  home.packages = with pkgs; [
    # Matugen и обои
    matugen
    imagemagick
    awww
    jq
    loupe

    # Музыка
    kew

    # Терминал и лаунчеры
    kitty
    rofi
    nautilus

    # Игры
    osu-lazer-bin

    # Скриншоты и буфер
    grim
    slurp
    wl-clipboard
    cliphist
    wtype

    # Шрифты
    nerd-fonts.jetbrains-mono
    inter
    noto-fonts-color-emoji

    # Система и медиа
    brightnessctl
    playerctl
  ];

  systemd.user.services.cliphist = {
    Unit.Description = "Clipboard history (cliphist)";
    Service = {
      ExecStart = "${pkgs.wl-clipboard}/bin/wl-paste -t text --watch ${pkgs.cliphist}/bin/cliphist store";
      Restart = "on-failure";
    };
    Install.WantedBy = [ "default.target" ];
  };

  xdg.mimeApps = {
    enable = true;
    defaultApplications = {
      "inode/directory" = [ "org.kde.dolphin.desktop" ];
    };
  };
}
