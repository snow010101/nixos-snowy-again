{ pkgs, ... }:

{
  services.gvfs.enable = true;
  services.udisks2.enable = true;
  services.tumbler.enable = true;

  xdg.portal = {
    enable = true;
    extraPortals = [
      pkgs.kdePackages.xdg-desktop-portal-kde
      pkgs.xdg-desktop-portal-gtk
    ];
    configPackages = [
      pkgs.kdePackages.xdg-desktop-portal-kde
    ];
  };

  environment.sessionVariables = {
    QT_QPA_PLATFORMTHEME = "qt6ct";
  };

  fonts.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
    inter
  ];

  environment.systemPackages = with pkgs; [
    kdePackages.dolphin
    kdePackages.kio-extras
    kdePackages.kdegraphics-thumbnailers
    kdePackages.ark
    qt6Packages.qt6ct          # <-- вместо kdePackages.qt6ct-kde
    adw-gtk3
    papirus-icon-theme
  ];
}
