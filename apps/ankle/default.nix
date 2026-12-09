{
  craneLib,
  commonArgs,
  cargoArtifacts,
}:

craneLib.buildPackage (
  commonArgs
  // {
    pname = "ankle";
    version = "0.1.0";
    inherit cargoArtifacts;
    cargoExtraArgs = "--package ankle";
  }
)
