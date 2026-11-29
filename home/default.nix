{
  lib,
  system,
  is_server,
  ...
}: {
  imports =
    [./common.nix]
    # pkgs is resolved after imports; use the platform passed by the flake here.
    ++ lib.optional (lib.hasSuffix "-darwin" system) ./darwin.nix
    ++ lib.optional (lib.hasSuffix "-linux" system) ./linux.nix
    ++ lib.optional (!is_server) ./fcitx5.nix;
}
