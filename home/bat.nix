{pkgs, ...}:
let
    catppuccin-bat = pkgs.fetchFromGitHub {
      owner = "catppuccin";
      repo = "bat";
      rev = "6810349b28055dce54076712fc05fc68da4b8ec0";
      sha256 = "sha256-lJapSgRVENTrbmpVyn+UQabC9fpV1G1e+CdlJ090uvg="; # 确保填写了哈希值
    };
in {
  programs.bat = {
    enable = true;
    themes = {
      "Catppuccin Macchiato" = {
        src = catppuccin-bat;
        file = "themes/Catppuccin%20Macchiato.tmTheme";
      };
    };
    config = {
      theme = "Catppuccin Macchiato";
    };
  };
}
