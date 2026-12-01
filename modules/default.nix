{
  pkgs,
  dotfiles,
  inputs,
  ...
}: {
  imports = [
    ./theme
    inputs.bootvine.nixosModules.default
  ];

  nixpkgs.overlays = [
    inputs.niri.overlays.niri
    (final: prev: {
      inherit (prev.lixPackageSets.latest) nixpkgs-review nix-eval-jobs nix-fast-build colmena;
    })
  ];
  nix.package = pkgs.lixPackageSets.latest.lix;

  nix = {
    settings = {
      experimental-features = ["nix-command" "flakes"];
      substituters = ["https://cache.nixos-cuda.org"];
      trusted-public-keys = ["cache.nixos-cuda.org:74DUi4Ye579gUqzH4ziL9IyiJBlDpMRn9MBN8oNan9M="];
    };
    nixPath = ["nixpkgs=${inputs.nixpkgs}"];
    channel.enable = false;
  };

  time.timeZone = "Europe/Berlin";

  users.users.${dotfiles.username}.shell = pkgs.nushell;

  home-manager = {
    backupFileExtension = "bak";
    users."${dotfiles.username}".imports = [
      ./home
      ./theme
    ];
  };
}
