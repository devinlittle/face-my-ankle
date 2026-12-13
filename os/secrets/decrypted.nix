let
  secrets = builtins.fromJSON (
    builtins.readFile "${builtins.getEnv "PWD"}/os/secrets/decrypted.json"
  );
in
{
  systemd.services.ankle.environment = {
    BONE_TO_PICK = secrets.bone_to_pick;
  };
}
