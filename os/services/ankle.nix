{ pkgs, ... }: {
  systemd = {
    tmpfiles.rules = [
      "d /var/lib/ankle 0750 root root -"
      "d /var/log/ankle 0750 root root -"
    ];

    services.ankle = {
      description = "ankle service";
      after = [
        "network.target"
        "achilles-api.service"
      ];
      wants = [ "achilles-api.service" ];
      wantedBy = [ "multi-user.target" ];

      environment = {
        FACE_ENDPOINT = "https://api.devinlittle.net/ankleface.v1.AnkleFace";
        LOG_DIR = "/var/log/ankle";
        RUST_LOG = "info";
      };

      serviceConfig = {
        ExecStart = "${pkgs.ankle}/bin/ankle";
        LogsDirectory = "ankle";
        StandardOutput = "append:/var/log/ankle/stdout.log";
        StandardError = "append:/var/log/ankle/stderr.log";
        Restart = "on-failure";
      };
    };
  };
}
