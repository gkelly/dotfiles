{ pkgs, ... }:

{
  home.packages = with pkgs; [
    # Go
    go
    gopls

    # Rust
    cargo
    clippy
    rust-analyzer
    rustc
    rustfmt
  ];
}
