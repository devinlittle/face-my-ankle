{ pkgs, ... }: {

  networking.interfaces.ap0.ipv4.addresses = [
    {
      address = "172.30.30.1";
      prefixLength = 24;
    }
  ];

  systemd.services.create-ap0 = {
    description = "Create virtual AP interface ap0";
    wantedBy = [
      "hostapd.service"
      "network-addresses-ap0.service"
    ];
    before = [
      "hostapd.service"
      "network-addresses-ap0.service"
    ];
    after = [ "sys-subsystem-net-devices-wlan0.device" ];
    path = [
      pkgs.iw
      pkgs.iproute2
    ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      ExecStart = pkgs.writeShellScript "create-ap0" ''
        if ! ip link show ap0 >/dev/null 2>&1; then
          iw phy phy0 interface add ap0 type __ap
        fi
        ip link set ap0 up
      '';
      ExecStop = "${pkgs.iw}/bin/iw dev ap0 del";
    };
  };

  services.hostapd = {
    enable = true;
    radios.ap0 = {
      band = "2g";
      channel = 6;
      wifi4.enable = false;

      networks.ap0 = {
        ssid = "Ankle Monitor";
        authentication = {
          mode = "wpa2-sha1";
          wpaPassword = "password";
        };
      };
    };
  };

  systemd.services.hostapd = {
    after = [
      "create-ap0.service"
      "network-addresses-ap0.service"
      "wpa_supplicant.service"
    ];
    requires = [ "create-ap0.service" ];
  };

  services.dnsmasq = {
    enable = true;
    resolveLocalQueries = false;
    settings = {
      interface = "ap0";
      bind-interfaces = true;
      except-interface = "lo";
      dhcp-range = "172.30.30.10,172.30.30.100,12h";
      dhcp-option = [
        "3,172.30.30.1"
        "6,172.30.30.1"
      ];
      address = [
        "/ankle.local/172.30.30.1"
        "/config.ankle/172.30.30.1"
        "/ankle.monitor/172.30.30.1"
        "/monitor-THIS.ankle/172.30.30.1"
        "/feet.feet/172.30.30.1"
        "/ankle.feet/172.30.30.1"
        "/api.config.ankle/172.30.30.1"
      ];
    };
  };

  systemd.services.dnsmasq = {
    after = [
      "create-ap0.service"
      "network-addresses-ap0.service"
      "hostapd.service"
    ];
    requires = [
      "create-ap0.service"
      "network-addresses-ap0.service"
    ];
  };

  networking.firewall.enable = false;
}
