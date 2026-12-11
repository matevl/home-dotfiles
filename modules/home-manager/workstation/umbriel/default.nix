{ config, lib, ... }:

{
  config = lib.mkIf config.myHomeSettings.desktopEnvironmentConfig.enable {
    xdg.configFile = {
      "umbriel/config.toml".source = ./config.toml;
      "umbriel/config.toml".force = true;
    };
  };
}
