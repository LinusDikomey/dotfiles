{
  lib,
  pkgs,
  ...
}: {
  xdg.mimeApps = lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
    enable = true;
    defaultApplications = let
      browser = "firefox.desktop";
    in {
      "image/png" = browser;
      "text/html" = browser;
      "x-scheme-handler/http" = browser;
      "x-scheme-handler/https" = browser;
      "x-scheme-handler/about" = browser;
      "x-scheme-handler/unknown" = browser;
      "application/pdf" = browser;
      "inode/directory" = "org.gnome.Nautilus.desktop";
      "video/*" = "vlc.desktop";
    };
  };
}
