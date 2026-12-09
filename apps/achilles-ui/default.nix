{
  lib,
  stdenv,
  bun,
  nodejs,
  makeWrapper,
}:

let
  depsSrc = lib.fileset.toSource {
    root = ../..;
    fileset = lib.fileset.unions [
      ../../package.json
      ./package.json
      ../../bun.lock
    ];
  };

  appSrc = lib.fileset.toSource {
    root = ../..;
    fileset = lib.fileset.unions [
      ../../package.json
      ../../bun.lock
      ./package.json
      ./src
      ./static
      ./vite.config.ts
      ./tsconfig.json
    ];
  };

  nodeModules = stdenv.mkDerivation {
    pname = "achilles-ui";
    version = "0.0.1";
    src = depsSrc;

    nativeBuildInputs = [
      bun
      makeWrapper
    ];
    dontConfigure = true;

    buildPhase = ''
      export HOME=$TMPDIR
      bun install --frozen-lockfile --no-progress
    '';

    installPhase = ''
      mkdir -p $out
      cp -a node_modules $out/
      if [ -d apps/achilles-ui/node_modules ]; then
        mkdir -p $out/apps/achilles-ui
        cp -a apps/achilles-ui/node_modules $out/apps/achilles-ui/
      fi
    '';

    outputHashMode = "recursive";
    outputHashAlgo = "sha256";
    outputHash = "sha256-62rqgVSUTaa6/T8Q2AXEiD0kXtCYtd7wvHVeLlMLawc=";
  };
in
stdenv.mkDerivation {
  pname = "achilles-ui";
  version = "0.0.1";
  src = appSrc;

  nativeBuildInputs = [
    bun
    nodejs
  ];

  buildPhase = ''
    export HOME=$TMPDIR
    export LD_LIBRARY_PATH="${lib.makeLibraryPath [ stdenv.cc.cc.lib ]}:$LD_LIBRARY_PATH"

    cp -a ${nodeModules}/node_modules ./
    chmod -R +w node_modules

    if [ -d ${nodeModules}/apps/achilles-ui/node_modules ]; then
      mkdir -p apps/achilles-ui
      cp -a ${nodeModules}/apps/achilles-ui/node_modules ./apps/achilles-ui/
      chmod -R +w apps/achilles-ui/node_modules
    fi

    patchShebangs --build node_modules apps/achilles-ui/node_modules

    pushd apps/achilles-ui
    bun --bun run prepare
    bun --bun ./node_modules/.bin/vite build
    popd
  '';

  installPhase = ''
    mkdir -p $out/bin
    cp apps/achilles-ui/build/achilles-ui $out/bin/
    cp apps/achilles-ui/build/achilles-ui.map $out/bin/
  '';

  dontStrip = true;
}
