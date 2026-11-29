{
  username,
  lib,
  pkgs,
  ...
}: {
  home.homeDirectory = lib.mkDefault "/home/${username}";
  home.packages = [pkgs.iproute2];
}
