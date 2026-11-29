{
  description = "Nix Config for Home Manager and Nix-Darwin";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-darwin = {
      url = "github:nix-darwin/nix-darwin/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = {
    self,
    nixpkgs,
    home-manager,
    nix-darwin,
    ...
  }: let
    inherit (nixpkgs) lib;
    cfg = lib.importTOML ./config.toml;
    hostnames = map (host: host.hostname) cfg.hosts;
    hosts = assert lib.assertMsg (cfg.hosts != []) "config.toml: hosts must not be empty";
    assert lib.assertMsg (builtins.length hostnames == builtins.length (lib.unique hostnames)) "config.toml: hostnames must be unique";
    assert lib.assertMsg (lib.all (host: builtins.match "[a-zA-Z0-9][a-zA-Z0-9_-]*" host.hostname != null) cfg.hosts) "config.toml: use short hostnames containing letters, digits, hyphens or underscores";
    assert lib.assertMsg (lib.all (host: lib.elem host.system ["aarch64-darwin" "x86_64-darwin" "aarch64-linux" "x86_64-linux"]) cfg.hosts) "config.toml: unsupported system";
    assert lib.assertMsg (lib.all (host: lib.elem host.deployment ["home" "darwin"]) cfg.hosts) "config.toml: deployment must be home or darwin";
    assert lib.assertMsg (lib.all (host: host.deployment != "darwin" || lib.hasSuffix "-darwin" host.system) cfg.hosts) "config.toml: darwin deployment requires a Darwin system";
      cfg.hosts;
    darwinHosts = builtins.filter (host: host.deployment == "darwin") hosts;
    allSystems = lib.unique (map (host: host.system) hosts);
    genSpecialArgs = host: {
      inherit (cfg) username;
      inherit (host) system hostname;
      is_server = host.is_server or false;
    };
  in {
    # Expose the same inventory to the command-line entry point.
    lib = {
      inherit (cfg) username;
      hosts = lib.listToAttrs (map (host: lib.nameValuePair host.hostname host) hosts);
    };

    homeConfigurations = lib.listToAttrs (map (host: {
        name = "${cfg.username}@${host.hostname}";
        value = home-manager.lib.homeManagerConfiguration {
          pkgs = nixpkgs.legacyPackages.${host.system};
          extraSpecialArgs = genSpecialArgs host;
          modules = [./home];
        };
      })
      hosts);

    # iterate all darwin hosts
    darwinConfigurations = lib.listToAttrs (map (host: {
        name = host.hostname;
        value = nix-darwin.lib.darwinSystem {
          system = host.system;
          specialArgs = genSpecialArgs host;
          modules = [
            ./darwin
          ];
        };
      })
      darwinHosts);

    # Force evaluation of every activation target, including Home Manager.
    checks = lib.genAttrs allSystems (system:
      lib.listToAttrs (
        map (host: lib.nameValuePair "home-${host.hostname}" self.homeConfigurations."${cfg.username}@${host.hostname}".activationPackage)
        (builtins.filter (host: host.system == system) hosts)
        ++ map (host: lib.nameValuePair "darwin-${host.hostname}" self.darwinConfigurations.${host.hostname}.system)
        (builtins.filter (host: host.system == system) darwinHosts)
      ));

    formatter = lib.genAttrs allSystems (system: nixpkgs.legacyPackages.${system}.alejandra);
  };
}
