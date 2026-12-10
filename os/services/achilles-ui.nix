{ pkgs, ... }: {
  systemd.services.achilles-ui = {
    description = "achilles-ui service";
    after = [
      "network.target"
      "achilles-api.service"
    ];
    wants = [ "achilles-api.service" ];
    wantedBy = [ "multi-user.target" ];

    environment = {
      HOST = "0.0.0.0";
      PORT = "80";
    };

    serviceConfig = {
      ExecStart = "${pkgs.achilles-ui}/bin/achilles-ui";
      Restart = "on-failure";
    };
  };
}
