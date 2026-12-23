{ config, ... }:

{
  services.network-manager-applet.enable = config.myHomeSettings.niri.enable;
}
