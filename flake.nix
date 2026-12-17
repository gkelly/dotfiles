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
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Keep upstream's Nixpkgs pin; following ours would miss cache.numtide.com.
    llm-agents.url = "github:numtide/llm-agents.nix";
  };

  outputs =
    {
      self,
      nixpkgs,
      home-manager,
      llm-agents,
    }:
    let
      inherit (nixpkgs) lib;
      systems = [
        "aarch64-linux"
        "x86_64-linux"
      ];
      pkgsFor = system: nixpkgs.legacyPackages.${system};
      forAllSystems = lib.genAttrs systems;
      homeConfiguration =
        system:
        home-manager.lib.homeManagerConfiguration {
          pkgs = pkgsFor system;
          extraSpecialArgs = {
            llmAgents = llm-agents.packages.${system};
            selfPkgs = self.packages.${system};
          };
          modules = [ ./home ];
        };
    in
    {
      formatter = forAllSystems (system: (pkgsFor system).nixfmt-tree);

      packages = forAllSystems (system: {
        install-agy-apparmor = (pkgsFor system).callPackage ./pkgs/install-agy-apparmor.nix { };
      });

      checks = forAllSystems (
        system:
        let
          pkgs = pkgsFor system;
        in
        {
          home = self.homeConfigurations."gkelly-${system}".activationPackage;

          statix = pkgs.runCommand "statix" { } ''
            cd ${self}
            ${lib.getExe pkgs.statix} check .
            touch "$out"
          '';

          deadnix = pkgs.runCommand "deadnix" { } ''
            cd ${self}
            ${lib.getExe pkgs.deadnix} --fail .
            touch "$out"
          '';
        }
      );

      homeConfigurations = lib.genAttrs' systems (
        system: lib.nameValuePair "gkelly-${system}" (homeConfiguration system)
      );
    };
}
