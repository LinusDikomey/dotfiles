{
  lib,
  pkgs,
  config,
  ...
}: let
  inherit (lib) types;
  cfg = config.dotfiles.graphical;
in {
  imports = [
    ./discord.nix
    ./firefox.nix
    ./gammastep.nix
    ./gtkTheme.nix
    ./kitty.nix
    ./modkeys.nix
    ./niri.nix
    ./swaybg.nix
    ./swayidle.nix
    ./swaylock.nix
    ./swaync.nix
    ./waybar
    ./wlogout
    ./wofi.nix
    ./zed.nix
  ];

  options.dotfiles.graphical = {
    enable = lib.mkEnableOption "Enable graphical and desktop support";
    nvidia = lib.mkEnableOption "Enable support for nvidia GPU hardware";
    desktops = lib.mkOption {
      type = types.listOf (types.enum ["niri"]);
      default = [];
    };
    monitors = lib.mkOption {
      type = types.attrsOf types.attrs;
    };
    op1w-mouse = lib.mkEnableOption "Enable op1w mouse battery percentage support";
  };

  config = lib.mkIf cfg.enable {
    home.packages = with pkgs;
      [
        config.dotfiles.theme.font.package

        obsidian
        spotify
        signal-desktop
        qbittorrent
        keymapp
        # bitwarden-desktop
      ]
      ++ lib.optionals pkgs.stdenv.hostPlatform.isLinux [
        wl-clipboard
        nautilus
        crosspipe
        lxqt.lxqt-policykit

        blueman
        mullvad-vpn
        vlc
        kdePackages.kdenlive
      ]
      ++ lib.optionals pkgs.stdenv.hostPlatform.isDarwin [
        vlc-bin
      ];

    programs.thunderbird.enable = true;

    xdg.portal = lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
      enable = true;
      xdgOpenUsePortal = true;
    };

    home.sessionVariables = {
      NIXOS_OZONE_WL = "1";
      SDL_VIDEODRIVER = "wayland";
    };

    services = lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
      polkit-gnome.enable = true;
      gnome-keyring.enable = true;
      network-manager-applet.enable = true;
      mpris-proxy.enable = true;
    };
  };
}
