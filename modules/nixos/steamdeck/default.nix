{
  config,
  inputs,
  lib,
  pkgs,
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
        desktopSession = lib.mkDefault "gnome";
      };

      decky-loader.enable = lib.mkDefault true;
    };

    environment = {
      gnome.excludePackages = with pkgs; [
        gnome-tour
        gnome-console
        epiphany
        geary
        gnome-music
        gnome-calendar
        gnome-contacts
        gnome-maps
        gnome-weather
      ];

      sessionVariables.NIXOS_OZONE_WL = "1";
    };

    services.desktopManager.gnome.enable = lib.mkDefault true;
  };
}
