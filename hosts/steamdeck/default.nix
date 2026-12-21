{ config, ... }:

{
  imports = [
    ../../modules/nixos/steamdeck
    ./hardware-configuration.nix
  ];

  networking.hostName = config.myNixosSettings.hostName;

  myNixosSettings = {
    hostName = "steamdeck";
    game = {
      enable = true;
      remote.enable = false;
    };
    tailscale = {
      enable = true;
      routingFeatures = "client";
    };
    stateVersion = "26.11";
  };

  home-manager.sharedModules = [
    {
      myHomeSettings = {
        desktopEnvironmentConfig.enable = false;
        stateVersion = "26.11";
      };
    }
  ];
}
