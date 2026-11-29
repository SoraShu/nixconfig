{
  username,
  lib,
  pkgs,
  ...
}: let
  brewPrefix =
    if pkgs.stdenv.hostPlatform.isAarch64
    then "/opt/homebrew"
    else "/usr/local";
in {
  home.homeDirectory = lib.mkDefault "/Users/${username}";
  home.sessionPath = ["${brewPrefix}/bin" "${brewPrefix}/sbin"];
  home.packages = [pkgs.iproute2mac];

  programs.fish.interactiveShellInit = ''
    if type -q orbctl
      orbctl completion fish | source
    end
  '';
}
