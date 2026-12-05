{pkgs, ...}: let
  batTheme = import ./themes/catppuccin-bat.nix {inherit pkgs;};
  yaziTheme = pkgs.fetchFromGitHub {
    owner = "catppuccin";
    repo = "yazi";
    rev = "41f24ed142e34109a9a65a5dfe58c1b4eb6d2fd9";
    hash = "sha256-Og33IGS9pTim6LEH33CO102wpGnPomiperFbqfgrJjw=";
  };
in {
  programs.yazi = {
    enable = true;
    enableFishIntegration = true;
    shellWrapperName = "yy";
    initLua = ''
      require("git"):setup()
    '';
    plugins = {
      "git" = pkgs.yaziPlugins.git;
    };
    settings = fromTOML ''
      [[plugin.prepend_fetchers]]
      url = "*"
      run = "git"
      group = "git"

      [[plugin.prepend_fetchers]]
      url = "*/"
      run = "git"
      group = "git"
    '';
  };

  xdg.configFile = {
    "yazi/theme.toml".source = "${yaziTheme}/themes/macchiato/catppuccin-macchiato-blue.toml";
    "yazi/Catppuccin-macchiato.tmTheme".source = "${batTheme.src}/${batTheme.file}";
  };
}
