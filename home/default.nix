{
  config,
  inputs,
  pkgs,
  ...
}:

let
  inherit (pkgs.stdenv.hostPlatform) system;
  llm-agents = inputs.llm-agents.packages.${system};
  selfPkgs = inputs.self.packages.${system};
in
{
  imports = [
    ./agy.nix
    ./dev.nix
    ./git.nix
    ./helix.nix
    ./tmux.nix
    ./zsh.nix
  ];

  home.username = "gkelly";
  home.homeDirectory = "/home/gkelly";
  news.display = "silent";
  targets.genericLinux.enable = true;

  xdg.userDirs = {
    enable = true;
    desktop = config.home.homeDirectory;
    documents = config.home.homeDirectory;
    download = config.home.homeDirectory;
    music = config.home.homeDirectory;
    pictures = config.home.homeDirectory;
    publicShare = config.home.homeDirectory;
    templates = config.home.homeDirectory;
    videos = config.home.homeDirectory;
  };

  programs.home-manager.enable = true;

  programs.alacritty = {
    enable = true;
    settings.selection.save_to_clipboard = true;
  };

  programs.fzf.enable = true;

  home.packages =
    (with pkgs; [
      age
      age-plugin-yubikey
      cachix
      eza
      fd
      gh
      ripgrep
    ])
    ++ [ selfPkgs.install-agy-apparmor ]
    ++ (with llm-agents; [
      antigravity-cli
      claude-code
      codex
      pi
    ]);

  home.stateVersion = "26.05";
}
