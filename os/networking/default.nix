{
  imports = [
    ./wireless.nix
    ./ap.nix
  ];

  networking = {
    hostName = "AnkleMonitor";
    networkmanager = {
      enable = true;
      wifi.backend = "wpa_supplicant";
      unmanaged = [ "ap0" ];
    };
  };
}
