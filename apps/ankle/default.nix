{
  craneLib,
  commonArgs,
}:

let
  ankleArgs = commonArgs // {
    pname = "ankle";
    version = "0.1.0";
    cargoExtraArgs = "--package ankle";
  };

  cargoArtifacts = craneLib.buildDepsOnly ankleArgs;
in
craneLib.buildPackage (
  ankleArgs
  // {
    inherit cargoArtifacts;
  }
)

/*
  craneLib.buildPackage (
    commonArgs
    // {
      pname = "ankle";
      version = "0.1.0";
      inherit cargoArtifacts;
      cargoExtraArgs = "--package ankle";
    }
  ,)
*/
