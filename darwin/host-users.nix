{
  hostname,
  username,
  pkgs,
  ...
}: {
  networking.hostName = hostname;
  networking.computerName = hostname;
  system.defaults.smb.NetBIOSName = hostname;

  users.users."${username}" = {
    home = "/Users/${username}";
    description = username;
    shell = pkgs.fish;
  };

  system.primaryUser = username;

  nix.settings.trusted-users = [username];
}
