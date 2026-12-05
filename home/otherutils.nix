{pkgs, ...}: {
  # Top utils
  programs.htop.enable = true;
  programs.btop.enable = true;
  programs.bottom.enable = true;

  # parsers
  programs.jq.enable = true;

  # manual
  programs.tealdeer = {
    enable = true;
    settings.updates.auto_update = true;
  };

  # alternative utils
  programs.ripgrep.enable = true;
  programs.fd.enable = true;
  programs.zellij.enable = true;
  programs.fzf = {
    enable = true;
    enableFishIntegration = true;
  };
  programs.eza.enable = true;
  programs.zoxide = {
    enable = true;
    enableFishIntegration = true;
    enableBashIntegration = true;
  };

  # fetch
  programs.fastfetch.enable = true;

  # github
  programs.gh.enable = true;

  # languages: python
  programs.uv = {
    enable = true;
    # settings = fromTOML ''
    # [[index]]
    # url = "https://mirrors.cernet.edu.cn/pypi/web/simple"
    # default = true
    # '';
  };

  programs.bun.enable = true;

  # pay-respects
  programs.pay-respects = {
    enable = true;
    enableFishIntegration = true;
  };
  # nix-index (required by pay-respects)
  programs.nix-index = {
    enable = true;
    enableFishIntegration = true;
    enableBashIntegration = true;
  };

  # other utils managed by home.packages
  home.packages = with pkgs; [
    just
    q
    mosh
    duf
    dust
    wget
    p7zip
    dos2unix
    onefetch

    tinymist
    typst

    rage
    age-plugin-yubikey
    yubikey-manager

    alejandra
    nixd

    nodejs
    pnpm
    go
  ];
}
