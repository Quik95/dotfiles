{
  pkgs,
  lib,
}: {
  pkg,
  binary,
  vars,
}: let
  exportCmd =
    lib.concatStringsSep "; "
    (lib.mapAttrsToList (
        name: path: "export ${name}=\"$(${pkgs.coreutils}/bin/cat ${lib.escapeShellArg (toString path)})\""
      )
      vars);
in
  pkgs.symlinkJoin (
    {
      name = "${pkg.pname or pkg.name}-wrapped";
      meta.mainProgram = binary;
      paths = [pkg];
      nativeBuildInputs = [pkgs.makeWrapper];
      postBuild = ''
        wrapProgram $out/bin/${binary} --run ${lib.escapeShellArg exportCmd}
      '';
    }
    // lib.optionalAttrs (pkg ? version) {
      inherit (pkg) version;
    }
  )
