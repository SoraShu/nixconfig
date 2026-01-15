{
  username,
  is_darwin,
  lib,
  ...
}: {
  home = {
    username = username;
    homeDirectory =
      if is_darwin
      then "/Users/${username}"
      else "/home/${username}";
    stateVersion = "25.11"; # Please read the comment before changing.
    sessionPath =
      [
        "~/.local/bin"
      ]
      ++ lib.optionals is_darwin [
        "/opt/homebrew/bin"
        "/opt/homebrew/sbin"
      ];
  };

  programs.home-manager.enable = true;
}
