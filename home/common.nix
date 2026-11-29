{
  username,
  config,
  pkgs,
  ...
}: {
  imports = [
    ./bash.nix
    ./bat.nix
    ./direnv.nix
    ./fish.nix
    ./nh.nix
    ./otherutils.nix
    ./starship.nix
    ./yazi.nix
  ];

  home = {
    inherit username;
    stateVersion = "25.11"; # Compatibility baseline; do not bump with dependency updates.
    sessionVariables = {
      EDITOR = "nvim";
    };
    sessionPath = ["${config.home.homeDirectory}/.local/bin"];
    # Also make the personal environment usable on a home-only Linux host.
    packages = with pkgs; [git neovim openssh];
  };

  programs.home-manager.enable = true;

  # Binary caches and their trusted keys belong to the host's Nix configuration.
}
