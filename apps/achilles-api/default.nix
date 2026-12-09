{
  craneLib,
  commonArgs,
  cargoArtifacts,
}:

craneLib.buildPackage (
  commonArgs
  // {
    pname = "achilles-api";
    version = "0.1.0";
    inherit cargoArtifacts;
    cargoExtraArgs = "--package achilles-api";
  }
)
