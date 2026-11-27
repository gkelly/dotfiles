{
  description = "Home Manager configuration and packages for gkelly's Linux machines";

  nixConfig = {
    extra-substituters = [
      "https://cache.numtide.com"
    ];
    extra-trusted-public-keys = [
      "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
    ];
  };

  inputs = {
    # Keep upstream's Nixpkgs pin; following ours would miss cache.numtide.com.
    llm-agents.url = "github:numtide/llm-agents.nix";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixpkgs.url = "github:nixos/nixpkgs/nixpkgs-unstable";
  };

  outputs =
    {
      self,
      nixpkgs,
      home-manager,
      ...
    }@inputs:
    let
      inherit (nixpkgs) lib;
      systems = [
        "aarch64-linux"
        "x86_64-linux"
      ];
      pkgsFor = system: nixpkgs.legacyPackages.${system};
      forAllSystems = f: lib.genAttrs systems (system: f (pkgsFor system));
      packagesFor = pkgs: {
        install-agy-apparmor = pkgs.callPackage ./pkgs/install-agy-apparmor.nix { };
      };
      homeConfiguration =
        pkgs:
        home-manager.lib.homeManagerConfiguration {
          inherit pkgs;
          extraSpecialArgs = { inherit inputs; };
          modules = [ ./home ];
        };
    in
    {
      formatter = forAllSystems (pkgs: pkgs.nixfmt-tree);

      packages = forAllSystems packagesFor;

      # Build the whole home configuration, which `nix flake check` otherwise only evaluates.
      checks = lib.genAttrs systems (system: {
        home = self.homeConfigurations."gkelly-${system}".activationPackage;
      });

      homeConfigurations = lib.listToAttrs (
        map (system: lib.nameValuePair "gkelly-${system}" (homeConfiguration (pkgsFor system))) systems
      );
    };
}
