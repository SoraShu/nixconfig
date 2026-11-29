{
  pkgs,
  lib,
  ...
}: {
  home.packages = [pkgs.fcitx5-pinyin-zhwiki];
  home.file.".local/share/fcitx5/pinyin/dictionaries" = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
    source = "${pkgs.fcitx5-pinyin-zhwiki}/share/fcitx5/pinyin/dictionaries";
    recursive = true;
  };
}
