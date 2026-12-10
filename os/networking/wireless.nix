{ nixos-raspberrypi, ... }:
{
  imports = [
    nixos-raspberrypi.nixosModules.raspberry-pi-02.wireless
  ];
}
