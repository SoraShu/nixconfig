{pkgs, ...}: let
  theme = import ./themes/catppuccin-bat.nix {inherit pkgs;};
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
      id  = "git"
      url = "*"
      run = "git"

      [[plugin.prepend_fetchers]]
      id  = "git"
      url = "*/"
      run = "git"
    '';

    theme = builtins.fromTOML (builtins.readFile ./themes/yazi-macchiato.toml);
  };

  xdg.configFile."yazi/Catppuccin-macchiato.tmTheme".source = "${theme.src}/${theme.file}";
}
