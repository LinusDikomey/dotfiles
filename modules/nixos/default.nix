{
  dotfiles,
  pkgs,
  ...
}: {
  imports = [
    ./gaming.nix
    ./sddm.nix
    ./dyndns.nix
    ./gitea.nix
    ./ssh.nix
    ./blocky.nix
    ./desktop.nix
    ./nvidia.nix
  ];

  boot.kernelPackages = pkgs.linuxPackages_latest;

  users.users.${dotfiles.username} = {
    isNormalUser = true;
    extraGroups = ["wheel"];
  };

  networking = {
    firewall.enable = true;
  };

  security.rtkit.enable = true;
  security.sudo-rs = {
    enable = true;
    extraConfig = ''
      Defaults pwfeedback
    '';
  };

  programs.nix-ld = {
    enable = true;
    libraries = with pkgs; [
      libX11
      libXext
      libXrender
      libXrandr
      pipewire
      jack2
      stdenv.cc.cc.lib
      wayland
      libxkbcommon
      libGL
      libpulseaudio
      alsa-lib
    ];
  };

  boot = {
    loader = {
      systemd-boot.enable = true;
      efi.canTouchEfiVariables = true;
    };
  };

  system.stateVersion = "24.11";
}
