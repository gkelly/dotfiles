{
  config,
  llmAgents,
  pkgs,
  selfPkgs,
  ...
}:

{
  imports = [
    ./agy.nix
    ./dev.nix
    ./git.nix
    ./helix.nix
    ./tmux.nix
    ./zsh.nix
  ];

  home = {
    username = "gkelly";
    homeDirectory = "/home/gkelly";

    packages =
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
      ++ (with llmAgents; [
        antigravity-cli
        claude-code
        codex
        pi
      ]);

    stateVersion = "26.05";
  };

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

  programs = {
    home-manager.enable = true;

    alacritty = {
      enable = true;
      settings.selection.save_to_clipboard = true;
    };

    fzf.enable = true;
  };
}
