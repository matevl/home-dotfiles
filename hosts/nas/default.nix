{ config, inputs, ... }:

{
  imports = [
    inputs.nixos-hardware.nixosModules.common-cpu-amd
    inputs.nixos-hardware.nixosModules.common-pc-ssd
    ../../modules/nixos/nas
    ./hardware-configuration.nix
  ];

  boot = {
    kernelParams = [
      "pcie_aspm=off"
      "amdgpu.runpm=0"
      "consoleblank=0"
      "processor.max_cstate=1"
    ];
  };

  networking.hostName = config.myNixosSettings.hostName;

  myNixosSettings = {
    hostName = "nas";
    username = "nas";
    stateVersion = "26.05";
  };

  home-manager.sharedModules = [
    {
      myHomeSettings = {
        stateVersion = "26.05";
      };
    }
  ];
}
