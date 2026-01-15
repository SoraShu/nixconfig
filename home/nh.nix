{pwd, ...}: let
in {
  programs.nh = {
    enable = true;
    flake = pwd;
    clean.enable = true;
  };
}
