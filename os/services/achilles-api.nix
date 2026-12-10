{ pkgs, ... }: {
  systemd.services.achilles-api = {
    description = "achilles-api service";
    after = [
      "network.target"
      "dbus.service"
      "NetworkManager.service"
      "wpa_supplicant.service"
    ];
    wants = [ "NetworkManager.service" ];
    wantedBy = [ "multi-user.target" ];

    environment = {
      HOST = "0.0.0.0";
      PORT = "3000";
      DB_PATH = "/var/lib/achilles/achilles.db";
      LOG_DIR = "/var/log/achilles";
      HASH_SECRET = "abc123XYZ345";
      JWT_SECRET = "abc123XYZ345";
      RUST_LOG = "info";
    };

    serviceConfig = {
      ExecStart = "${pkgs.achilles-api}/bin/achilles-api";
      StateDirectory = "achilles";
      LogsDirectory = "achilles";
      StandardOutput = "append:/var/log/achilles/stdout.log";
      StandardError = "append:/var/log/achilles/stderr.log";
      Restart = "on-failure";
    };
  };
}
