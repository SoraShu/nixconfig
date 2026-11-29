{pkgs, ...}: {
  programs.bat = {
    enable = true;
    themes = {
      "Catppuccin Macchiato" = import ./themes/catppuccin-bat.nix {inherit pkgs;};
    };
    config = {
      theme = "Catppuccin Macchiato";
    };
  };
}
