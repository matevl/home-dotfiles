{ config, ... }:

{
  services.network-manager-applet.enable = config.myHomeSettings.desktopEnvironmentConfig.enable;
}
