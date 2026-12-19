{ pkgs, ... }:

{
  home.packages = with pkgs; [ quickshell ];

  programs.quickshell = {
    enable = true;
    systemd.enable = true;
  };

  xdg.configFile."quickshell" = {
    source = ./shell;
    recursive = true;
  };
}
