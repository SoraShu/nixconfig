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
    nixpkgs,
    home-manager,
    nix-darwin,
    ...
  }: let
    hosts = nixpkgs.lib.importTOML ./hosts.toml;
    cfg = nixpkgs.lib.importTOML ./config.toml;
    isDarwin = system: nixpkgs.lib.hasSuffix "-darwin" system;
    darwinHosts = builtins.filter (h: isDarwin h.system) hosts.hosts;
    genSpecialArgs = host: {
      inherit (cfg) username pwd;
      inherit (host) system hostname;
      is_server = host.is_server or false;
      is_darwin = isDarwin host.system;
    };
  in {
    # use hosts.hosts to iterate and generate configurations
    homeConfigurations = nixpkgs.lib.listToAttrs (map (host: {
        name = "${cfg.username}@${host.hostname}";
        value = home-manager.lib.homeManagerConfiguration {
          pkgs = nixpkgs.legacyPackages.${host.system};
          extraSpecialArgs = genSpecialArgs host;
          modules = [./home];
        };
      })
      hosts.hosts);

    # iterate all darwin hosts
    darwinConfigurations = nixpkgs.lib.listToAttrs (map (host: {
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

    formatter = let
      allSystems = nixpkgs.lib.unique (map (h: h.system) hosts.hosts);
    in
      nixpkgs.lib.genAttrs allSystems (
        system:
          nixpkgs.legacyPackages.${system}.alejandra
      );
  };
}
