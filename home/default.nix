{lib, ...}: let
  allFiles = lib.filesystem.listFilesRecursive ./.;

  activeModules =
    builtins.filter (
      file: let
        filepath = toString file;
      in
        lib.hasSuffix ".nix" filepath
        && !(lib.hasSuffix "default.nix" filepath)
    )
    allFiles;
in {
  imports = activeModules;
}
