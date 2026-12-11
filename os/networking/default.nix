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
    firewall.enable = false;
  };

  boot.kernel.sysctl = {
    "net.ipv4.ip_forward" = 1;
    "net.ipv6.conf.all.forwarding" = 1;
  };
}
