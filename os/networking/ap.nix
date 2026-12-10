{ pkgs, ... }:

{
  systemd.services.create-ap0 = {
    description = "create ap0 interface for hostapd";
    before = [
      "hostapd.service"
      "network-addresses-ap0.service"
    ];
    after = [
      "sys-subsystem-net-devices-wlan0.device"
      "NetworkManager.service"
    ];
    wantedBy = [ "multi-user.target" ];
    path = [
      pkgs.iw
      pkgs.iproute2
    ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
    };
    script = ''
      if ! ip link show ap0 >/dev/null 2>&1; then
        iw dev wlan0 interface add ap0 type __ap
      fi
      ip link set ap0 up
    '';
  };

  networking.interfaces.ap0 = {
    useDHCP = false;
    ipv4.addresses = [
      {
        address = "172.30.30.1";
        prefixLength = 24;
      }
    ];
  };

  systemd.services.network-addresses-ap0 = {
    after = [ "create-ap0.service" ];
    requires = [ "create-ap0.service" ];
  };

  services.hostapd = {
    enable = true;
    radios.ap0 = {
      band = "2g";
      channel = 6;
      wifi4.enable = true;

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
      "NetworkManager.service"
    ];
    requires = [
      "create-ap0.service"
      "network-addresses-ap0.service"
    ];
  };

  systemd.services.dnsmasq-ap = {
    description = "DHCP + DNS for the onboarding/management ap";
    wantedBy = [ "multi-user.target" ];
    after = [
      "network.target"
      "hostapd.service"
      "network-addresses-ap0.service"
    ];
    wants = [ "hostapd.service" ];
    requires = [ "network-addresses-ap0.service" ];
    serviceConfig = {
      Type = "simple";
      ExecStart = toString [
        "${pkgs.dnsmasq}/bin/dnsmasq"
        "--keep-in-foreground"
        "--interface=ap0"
        "--bind-interfaces"
        "--except-interface=lo"
        "--dhcp-range=172.30.30.10,172.30.30.100,12h"
        "--dhcp-option=3,172.30.30.1"
        "--dhcp-option=6,172.30.30.1"
        "--address=/ankle.local/172.30.30.1"
        "--address=/config.ankle/172.30.30.1"
        "--address=/ankle.monitor/172.30.30.1"
        "--address=/monitor-THIS.ankle/172.30.30.1"
        "--address=/feet.feet/172.30.30.1"
        "--address=/ankle.feet/172.30.30.1"
        "--address=/api.config.ankle/172.30.30.1"
        "--no-resolv"
      ];
      Restart = "on-failure";
    };
  };
}
