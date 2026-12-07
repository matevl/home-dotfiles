{ config, ... }:
{
  programs = {
    # --- Shell tools ---
    bat.enable = true;
    direnv = {
      enable = true;
      nix-direnv.enable = true;
    };
    lazygit.enable = true;
    screen.enable = true;
    zoxide = {
      enable = true;
      enableBashIntegration = false;
      enableZshIntegration = true;
      options = [ "--cmd cd" ];
    };

    # NIX
    nh = {
      enable = true;
      flake = "${config.home.homeDirectory}/home-dotfiles";
    };

    nix-search-tv = {
      enable = true;
      enableTelevisionIntegration = true;
    };
  };
}
