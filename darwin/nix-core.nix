{lib, ...}: {
  nix = {
    enable = true;

    channel.enable = true;

    # package = pkgs.lix;
    optimise.automatic = true;

    settings = {
      # enable flakes globally
      experimental-features = [
        "nix-command"
        "flakes"
      ];

      # Lower numbers are preferred. Replace nix-darwin's implicit official entry.
      substituters = lib.mkForce [
        "https://mirrors.ustc.edu.cn/nix-channels/store?priority=10"
        "https://mirror.sjtu.edu.cn/nix-channels/store?priority=20"
        "https://nix-community.cachix.org?priority=30"
        "https://cache.nixos.org/?priority=40"
      ];
      trusted-public-keys = [
        "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
      ];
      builders-use-substitutes = true;

      # auto-optimise-store = true;
    };

    gc = {
      automatic = lib.mkDefault true;
      options = lib.mkDefault "--delete-older-than 7d";
    };
  };
}
