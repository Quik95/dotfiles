{
  lib,
  stdenvNoCC,
  bun,
  nodejs,
  makeWrapper,
  src,
}: let
  inherit (lib.importJSON "${src}/package.json") version;

  # Changes whenever bun.lock does: on a hash mismatch, copy the new hash here.
  nodeModules = stdenvNoCC.mkDerivation {
    pname = "ccstatusline-node-modules";
    inherit version src;
    nativeBuildInputs = [bun];
    dontConfigure = true;
    buildPhase = ''
      runHook preBuild
      export HOME=$TMPDIR
      bun install --frozen-lockfile --ignore-scripts --no-progress
      runHook postBuild
    '';
    installPhase = ''
      runHook preInstall
      cp -r node_modules $out
      runHook postInstall
    '';
    dontFixup = true;
    outputHashMode = "recursive";
    outputHash = "sha256-bfhtITfg+Ruu9v7lHT0EtC2/B0mD4Es7ynil+gM/1aA=";
  };
in
  stdenvNoCC.mkDerivation {
    pname = "ccstatusline";
    inherit version src;
    nativeBuildInputs = [bun makeWrapper];

    buildPhase = ''
      runHook preBuild
      export HOME=$TMPDIR
      # Not a symlink: bun resolves imports from the real path, outside node_modules.
      cp -r ${nodeModules} node_modules
      bun run build
      runHook postBuild
    '';

    installPhase = ''
      runHook preInstall
      mkdir -p $out/libexec/ccstatusline
      cp -r dist package.json $out/libexec/ccstatusline/
      makeWrapper ${lib.getExe nodejs} $out/bin/ccstatusline \
        --add-flags $out/libexec/ccstatusline/dist/ccstatusline.js
      runHook postInstall
    '';

    meta = {
      description = "Customizable status line formatter for Claude Code";
      homepage = "https://github.com/Quik95/ccstatusline";
      license = lib.licenses.mit;
      mainProgram = "ccstatusline";
    };
  }
