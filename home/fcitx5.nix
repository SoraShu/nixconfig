{
  pkgs,
  lib,
  is_server,
  is_darwin,
  ...
}: let
  # is_darwin = pkgs.stdenv.isDarwin;
  is_linux_desktop = !is_server && pkgs.stdenv.isLinux;
in {
  config = lib.mkMerge [
    {
      home.packages = [pkgs.fcitx5-pinyin-zhwiki];
    }
    (lib.mkIf is_darwin {
      home.file = {
        "./.local/share/fcitx5/pinyin/dictionaries" = {
          source = "${pkgs.fcitx5-pinyin-zhwiki}/share/fcitx5/pinyin/dictionaries";
          recursive = true;
        };
      };
    })
    (lib.mkIf is_linux_desktop {
      # do something for linux desktop only
    })
  ];
}
