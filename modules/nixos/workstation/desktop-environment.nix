{
  inputs,
  lib,
  pkgs,
  ...
}:

{
  imports = lib.optional (
    !builtins.pathExists "${inputs.nixpkgs}/nixos/modules/programs/wayland/umbriel.nix"
  ) "${inputs.nixpkgs-unstable}/nixos/modules/programs/wayland/umbriel.nix";

  environment = {
    systemPackages = [
      pkgs.unstable.dux-shell
      pkgs.unstable.quickshell
    ];

    # Disable unnecessary default GNOME applications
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

  programs.niri.enable = true;
  programs.umbriel = {
    enable = true;
    package = pkgs.unstable.umbriel;
  };
  services.desktopManager.gnome.enable = true;
}
