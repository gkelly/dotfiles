# dotfiles

Home Manager configuration for my non-NixOS Linux machines, as a Nix flake.

## Usage

Apply the configuration for the current architecture:

```sh
home-manager switch --flake ".#gkelly-$(uname -m)-linux"
```

On a machine without `home-manager` installed yet:

```sh
nix run home-manager/master -- switch --flake ".#gkelly-$(uname -m)-linux"
```

Other commands:

```sh
nix flake check   # lint with Statix and deadnix and build the home configuration
nix fmt           # format the Nix files
nix flake update  # update all inputs
```

## Layout

- `flake.nix`: inputs, packages, and the `gkelly-<system>` home configurations.
- `home/`: Home Manager modules.
- `pkgs/`: packages exposed by the flake.
  - `install-agy-apparmor`: installs the AppArmor profile that lets the Antigravity CLI build its sandbox.

## Codex Sandbox Issues

See [official sandbox docs](https://learn.chatgpt.com/docs/sandboxing?surface=app#app-prerequisites).
