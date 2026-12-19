{ config, pkgs, inputs, ... }:

{
  imports = [
    inputs.mango.hmModules.mango
    ./mango.nix
    ./matugen.nix
    ./quickshell.nix
    ./rofi.nix
  ];

  home.username = "snowflake";
  home.homeDirectory = "/home/snowflake";
  home.packages = with pkgs; [
  quickshell
  kitty
  matugen
  yazi
  swaylock
  wlogout
  brightnessctl
  playerctl
  grim
  slurp
  awww
  wl-clipboard
];
  programs.home-manager.enable = true;
  #programs.localsend.enable = true;
  home.stateVersion = "26.11";
}
