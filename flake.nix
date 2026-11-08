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

    llama-cpp = {
      # Share Nixpkgs while retaining upstream's CUDA architecture settings.
      url = "github:ggml-org/llama.cpp";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-gl-host.url = "github:numtide/nix-gl-host";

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
      llamaPackagesFor =
        pkgs:
        let
          system = pkgs.stdenv.hostPlatform.system;
          llama-cpp =
            (inputs.llama-cpp.packages.${system}.cuda.override {
              useWebUi = false;
            }).overrideAttrs {
              # Upstream retains this build dependency even with useWebUi disabled.
              webui = null;
            };
          nix-gl-host = inputs.nix-gl-host.packages.${system}.default;
        in
        {
          llama = pkgs.writeShellScriptBin "llama" ''
            exec ${nix-gl-host}/bin/nixglhost ${llama-cpp}/bin/llama-cli "$@"
          '';
          llama-server = pkgs.writeShellScriptBin "llama-server" ''
            exec ${nix-gl-host}/bin/nixglhost ${llama-cpp}/bin/llama-server "$@"
          '';
        };
      homeConfiguration =
        pkgs:
        home-manager.lib.homeManagerConfiguration {
          inherit pkgs;
          extraSpecialArgs = { inherit inputs; };
          modules = [ ./home.nix ];
        };
    in
    {
      formatter = forAllSystems (pkgs: pkgs.nixfmt);

      packages = forAllSystems llamaPackagesFor;

      homeConfigurations = lib.listToAttrs (
        map (system: lib.nameValuePair "gkelly-${system}" (homeConfiguration (pkgsFor system))) systems
      );
    };
}
