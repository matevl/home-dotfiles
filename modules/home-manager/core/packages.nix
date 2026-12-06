{ pkgs, ... }:
{
  home.packages = with pkgs; [
    # --- Shell tools ---
    ngrok
    # Git tools
    pre-commit

    # --- Code tools ---
    # C/C++
    gnumake
    clang-tools

    # Rust
    rustfmt

    # Python
    python3

    # NIX
    nix
    nixfmt-tree
    nixd
    nix-tree
    deadnix
  ];
}
