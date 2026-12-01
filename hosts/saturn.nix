{
  dotfiles,
  pkgs,
  inputs,
  ...
}: let
  inherit (dotfiles) username;
in {
  home-manager.users."${username}".dotfiles = {
    coding.enable = true;
    work.enable = false;
    gaming.enable = true;
    graphical = {
      desktops = ["niri"];
      enable = true;
      nvidia = true;
      monitors = rec {
        DP-4 = {
          desc = "GIGA-BYTE TECHNOLOGY CO., LTD. M28U 25070B000727";
          primary = true;
          resolution = {
            x = 3840;
            y = 2160;
          };
          framerate = 143.999;
          vrr = true;
          offset = {
            x = 0;
            y = 0;
          };
          scale = 1.5;
        };
        DP-3 = {
          desc = "Samsung Electric Company U28E590 H4LN302568";
          resolution = {
            x = 3840;
            y = 2160;
          };
          framerate = 60.0;
          offset = {
            x = builtins.floor (DP-4.resolution.x / DP-4.scale);
            y = 0;
          };
          scale = 1.5;
        };
      };
      city = "Aachen";
      op1w-mouse = true;
    };
  };

  environment.systemPackages = [
    (pkgs.unityhub.overrideAttrs (old: {
      postInstall =
        (old.postInstall or "")
        + ''
          wrapProgram $out/opt/unityhub/unityhub \
            --prefix LD_LIBRARY_PATH : "${pkgs.ncurses}/lib"
        '';
    }))
  ];

  dotfiles.ssh.enable = true;
  dotfiles.dyndns.enable = true;

  age.identityPaths = ["/home/linus/.ssh/id_ed25519"];

  boot.supportedFilesystems = ["ntfs" "nfs"];
  boot.binfmt.emulatedSystems = ["aarch64-linux"];

  # virtualisation.docker.enable = true;
  # users.users.${username}.extraGroups = ["docker"];

  networking = {
    networkmanager = {
      enable = true;
      plugins = [
        pkgs.networkmanager-openvpn
        pkgs.networkmanager-openconnect
      ];
    };
    firewall = {
      allowedTCPPorts = [22 25565 111 2049 4000 4001 4002];
      allowedUDPPorts = [9 111 2049 4000 4001 4002];
    };
    interfaces.enp4s0.wakeOnLan.enable = true;
    useNetworkd = false;
  };

  services.bootvine.enable = true;

  services.nfs.server = {
    enable = true;
    lockdPort = 4001;
    mountdPort = 4002;
    statdPort = 4000;
    extraNfsdConfig = '''';
    exports = ''
      /data/media 192.168.0.0/16(rw,sync,no_subtree_check,fsid=0,anonuid=1000,anongid=100)
    '';
  };

  fileSystems = {
    "/" = {
      device = "/dev/disk/by-uuid/66ef51db-c6d0-4da6-a1ad-9ca9d9cd1d69";
      fsType = "ext4";
      options = ["defaults" "noatime"];
    };

    "/boot" = {
      device = "/dev/disk/by-uuid/644D-0E5B";
      fsType = "vfat";
      options = ["fmask=0022" "dmask=0022"];
    };

    "/data" = {
      device = "/dev/disk/by-uuid/8e8b908d-a7d8-43e4-ac0a-d18ed28c1686";
      fsType = "ext4";
      options = ["defaults" "noatime" "barrier=1" "errors=remount-ro" "commit=300" "data=ordered"];
    };

    "/mnt/windows" = {
      device = "/dev/disk/by-uuid/224A39FF4A39CFF1";
      fsType = "ntfs";
      options = ["defaults" "nofail" "noatime"];
    };

    "/mnt/media" = {
      device = "192.168.2.108:/media";
      fsType = "nfs";
      options = [
        "x-systemd.automount"
        "noauto"
        "nofail"
        "noatime"
        "bg"
        "x-systemd.idle-timeout=600"
        "x-systemd.mount-timeout=3s"
      ];
    };
    "/export/media" = {
      device = "/data/media";
      options = ["bind"];
      fsType = "none";
    };
  };

  boot.initrd.availableKernelModules = ["xhci_pci" "ahci" "nvme" "usbhid" "usb_storage" "sd_mod"];
  boot.initrd.kernelModules = [];
  boot.kernelModules = ["kvm-intel" "wireguard"];
  boot.extraModulePackages = [];
  hardware.cpu.intel.updateMicrocode = true;

  nixpkgs.hostPlatform = "x86_64-linux";
}
