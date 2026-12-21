{
  config,
  inputs,
  lib,
  ...
}:

{
  imports = [
    inputs.jovian.nixosModules.default
    ../core
    ../features
  ];

  config = {
    myNixosSettings = {
      game = {
        enable = lib.mkDefault true;
        remote.enable = lib.mkDefault false;
      };
      tailscale = {
        enable = lib.mkDefault true;
        routingFeatures = lib.mkDefault "client";
      };
    };

    jovian = {
      devices.steamdeck = {
        enable = lib.mkDefault true;
        autoUpdate = lib.mkDefault true;
      };

      steam = {
        enable = lib.mkDefault true;
        autoStart = lib.mkDefault true;
        user = lib.mkDefault config.myNixosSettings.username;
        desktopSession = lib.mkDefault "plasma";
      };

      decky-loader.enable = lib.mkDefault true;
    };

    services.desktopManager.plasma6.enable = lib.mkDefault true;
  };
}
