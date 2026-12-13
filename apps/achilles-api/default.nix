{
  craneLib,
  commonArgs,
}:

let
  achillesArgs = commonArgs // {
    pname = "achilles-api";
    version = "0.1.0";
    cargoExtraArgs = "--package achilles-api";
  };

  cargoArtifacts = craneLib.buildDepsOnly achillesArgs;
in
craneLib.buildPackage (
  achillesArgs
  // {
    inherit cargoArtifacts;
  }
)

/*
  craneLib.buildPackage (
    commonArgs
    // {
      pname = "achilles-api";
      version = "0.1.0";
      inherit cargoArtifacts;
      cargoExtraArgs = "--package achilles-api";
    }
  )
*/
