{
  lib,
  pkgs,
  config,
  ...
}: let
  inherit (config.dotfiles.theme) variant accent;
in {
  config = lib.mkIf (pkgs.stdenv.hostPlatform.isLinux && config.dotfiles.graphical.enable) {
    # KDE can override this file so that home manager fails to activate after. It gets regenerated
    # when gtk is enabled here so just delete it
    home.activation.cleargtkrc = lib.hm.dag.entryAfter ["writeBoundary"] ''
      rm -f ~/.gtkrc-2.0
    '';
    gtk = {
      enable = true;
      theme = {
        name = "catppuccin-${variant}-${accent}-standard";
        package = pkgs.catppuccin-gtk.override {
          inherit variant;
          accents = [accent];
        };
      };
      iconTheme = {
        package = pkgs.catppuccin-papirus-folders.override {
          inherit accent;
          flavor = variant;
        };
        name = "Papirus-Dark";
      };
      gtk3.extraConfig = {
        gtk-application-prefer-dark-theme = true;
        gtk-menu-images = true;
        gtk-button-images = true;
        gtk-enable-animations = true;
      };
      gtk4.extraConfig.gtk-application-prefer-dark-theme = true;
    };
    home.packages = [pkgs.glib];
    dconf.settings = {
      "org/gnome/desktop/interface" = {
        color-scheme = "prefer-dark";
      };
    };

    home.pointerCursor = {
      enable = true;
      gtk.enable = true;
      package = pkgs.bibata-cursors;
      name = "Bibata-Modern-Classic";
      size = 10;
    };
  };
}
