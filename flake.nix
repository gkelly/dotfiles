{
  nixConfig = {
    extra-substituters = [
      "https://cache.numtide.com"
    ];
    extra-trusted-public-keys = [
      "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
    ];
  };

  inputs = {
    # Explicit names keep the lock graph readable when inputs are updated.
    flake-parts-llm-agents = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "llm-agents/nixpkgs";
    };

    llm-agents = {
      url = "github:numtide/llm-agents.nix";
      inputs.flake-parts.follows = "flake-parts-llm-agents";
    };

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    tmux-colors-solarized = {
      url = "github:seebi/tmux-colors-solarized";
      flake = false;
    };

    nixpkgs.url = "github:nixos/nixpkgs/nixpkgs-unstable";
  };

  outputs =
    { nixpkgs, home-manager, ... }@inputs:
    let
      inherit (nixpkgs) lib;
      systems = [
        "aarch64-linux"
        "x86_64-linux"
      ];
      pkgsFor = system: nixpkgs.legacyPackages.${system};
      forAllSystems = f: lib.genAttrs systems (system: f (pkgsFor system));
      homeConfiguration =
        pkgs:
        home-manager.lib.homeManagerConfiguration {
          inherit pkgs;
          extraSpecialArgs = { inherit inputs; };
          modules = [ ./home ];
        };
    in
    {
      formatter = forAllSystems (pkgs: pkgs.nixfmt);

      homeConfigurations = lib.listToAttrs (
        map (system: lib.nameValuePair "gkelly-${system}" (homeConfiguration (pkgsFor system))) systems
      );
    };
}
