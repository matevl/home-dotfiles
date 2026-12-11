{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.myHomeSettings.devTools;
in
{
  options.myHomeSettings.devTools.enable = lib.mkEnableOption "Dev tools, LSPs and compilers";

  config = lib.mkIf cfg.enable {
    programs = {
      # Python
      uv.enable = true;
      ruff.enable = true;

      # Helix extra LSPs
      helix.extraPackages = with pkgs; [
        python3Packages.python-lsp-server
        rust-analyzer
        clang-tools
        netcat
        lemminx
        yaml-language-server
        taplo
      ];
    };

    home = {
      packages = with pkgs; [
        # Rust
        rustc
        cargo
        clippy
        rustfmt

        # C++
        cmake
        clang-tools
      ];

      sessionVariables = {
        RUST_SRC_PATH = "${pkgs.rustPlatform.rustLibSrc}";
      };
    };
  };
}
