{ pkgs, ... }:

{
  home.packages = with pkgs; [
    # Go
    go
    gopls

    # Lean
    lean4

    # Rust
    cargo
    clippy
    rust-analyzer
    rustc
    rustfmt
  ];
}
