{ lib, ... }: {
  #"This file just imports all the other modules"

  imports = [
    ./configtxt.nix
    ./networking
    ./services
    ./user.nix

    ./hardware-configuration.nix
  ];

  /*
    fileSystems."/boot/firmware".options = lib.mkForce [
      "noatime"
      "noauto"
      "x-systemd.automount"
      "x-systemd.idle-timeout=1min"
    ];
    fileSystems."/".options = [ "noatime" ];
  */

  # Temp for capture card
  boot.kernelParams = [
    "video=HDMI-A-1:1920x1080M@60D"
  ];

  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];
    max-jobs = "auto";
    cores = 0;
    http-connections = 50;
    auto-optimise-store = true;
    trusted-users = [
      "root"
    ];
  };

  system.stateVersion = "26.05";
}
