{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.myHomeSettings.code;
in
{
  options.myHomeSettings.code.enable = lib.mkEnableOption "Most use Codings tools and compiler";

  config = lib.mkIf cfg.enable {
    programs = {
      # Python
      uv.enable = true;
      ruff.enable = true;
    };

    home = {
      packages = [
        # Rust
        pkgs.rustc
        pkgs.cargo
        pkgs.clippy

        # C++
        pkgs.cmake
      ];

      sessionVariables = {
        RUST_SRC_PATH = "${pkgs.rustPlatform.rustLibSrc}";
      };
    };
  };
}
