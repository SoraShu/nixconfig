{pkgs, ...}: {
  environment.systemPackages = with pkgs; [
    fish
    git
    neovim
    openssh
  ];

  environment.variables.EDITOR = "nvim";
  environment.shells = [pkgs.fish];

  fonts.packages = with pkgs; [
    nerd-fonts.caskaydia-cove
    maple-mono.NF-CN
  ];
  # program settings
  programs = {
    fish.enable = true;
    # direnv.enable = true;
  };

  # NOTE To make this work, homebrew need to be installed manually, see https://brew.sh
  homebrew = {
    enable = true;

    onActivation = {
      autoUpdate = false;
      cleanup = "zap";
    };

    taps = [];

    brews = ["mas"];

    casks = [
      "iina"
      "jordanbaird-ice"
      "orbstack"
      "raycast"
      "stats"
      "tailscale-app"
      "wezterm"
      "xbar"
      "zoom"
    ];

    masApps = {
      "Bitwarden" = 1352778147;
      "Lark" = 6449830127;
      "LocalSend" = 1661733229;
      "Microsoft Word" = 462054704;
      "QQ" = 451108668;
      "Telegram Lite" = 946399090;
      "TestFlight" = 899247664;
    };
  };
}
