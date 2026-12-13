{ pkgs, ... }: {
  systemd = {
    tmpfiles.rules = [
      "d /var/lib/achilles 0750 root root -"
      "d /var/log/achilles 0750 root root -"
    ];

    services.achilles-api = {
      description = "achilles-api service";
      before = [
        "ankle.service"
      ];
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
        HASH_SECRET = "HDSAHDSAHDHSADHSAH";
        JWT_SECRET = "DSHGJALDHUSADHUSWAYUEDW&Y*";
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
  };
}
