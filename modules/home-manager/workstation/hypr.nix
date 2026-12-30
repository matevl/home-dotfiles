{ config, lib, ... }:
{
  config = lib.mkIf config.myHomeSettings.niri.enable {
    services.hypridle = {
      enable = true;
      systemdTarget = "niri.service";
      settings = {
        general = {
          lock_cmd = "dms ipc lock lock";
          before_sleep_cmd = "loginctl lock-session";
          after_sleep_cmd = "niri msg action power-on-monitors";
        };

        listener = [
          {
            timeout = 300; # 5min
            on-timeout = "loginctl lock-session";
          }
          {
            timeout = 600; # 10min
            on-timeout = "niri msg action power-off-monitors";
            on-resume = "niri msg action power-on-monitors";
          }
          {
            timeout = 900; # 15min
            on-timeout = "systemctl suspend";
          }
        ];
      };
    };
  };
}
