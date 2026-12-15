{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.myNixosSettings.game;
in
{
  options.myNixosSettings.game = {
    enable = lib.mkEnableOption "Steam, Proton and gaming optimizations";
    remote.enable = lib.mkEnableOption "Active remote control like sunshine";
  };

  config = lib.mkIf cfg.enable {
    environment.systemPackages = [
      pkgs.steam-run
      pkgs.unstable.epic-games-launcher
    ];

    hardware = {
      graphics = {
        enable = true;
        enable32Bit = true;
      };

      xone.enable = true;
      steam-hardware.enable = true;
    };

    programs = {
      steam = {
        enable = true;
        remotePlay.openFirewall = true;
        localNetworkGameTransfers.openFirewall = true;
        dedicatedServer.openFirewall = true;
        gamescopeSession.enable = true;
        extraCompatPackages = with pkgs; [ proton-ge-bin ];
      };

      gamemode.enable = true;
      gamescope.enable = true;
    };

    services.sunshine = lib.mkIf cfg.remote.enable {
      enable = true;
      autoStart = true;
      capSysAdmin = true;
      openFirewall = true;
    };

    users.users.${config.myNixosSettings.username}.extraGroups = [ "uinput" ];
  };
}
