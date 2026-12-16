{
  pkgs,
  lib,
  osConfig,
  ...
}:
{
  config = lib.mkIf osConfig.myNixosSettings.game.enable {
    programs = {
      prismlauncher = {
        enable = true;
      };
    };

    home.packages = [
      pkgs.unstable.epic-games-launcher
    ];
  };
}
