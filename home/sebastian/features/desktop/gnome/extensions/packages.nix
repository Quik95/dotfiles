{
  pkgs,
  lib,
}: let
  # The gcampax extensions on extensions.gnome.org track the next shell
  # release (51 while nixpkgs ships shell 50), so GNOME marks them out of
  # date. Until nixpkgs ships shell 51, take the copies bundled with
  # gnome-shell-extensions, which match the shell, one directory at a time so
  # the others stay out of the profile. From 51 on this falls back to the
  # extensions.gnome.org package by itself and a warning asks to drop it.
  gcampaxFromBundle = lib.versionOlder pkgs.gnome-shell.version "51";
  gcampaxExtension = name: fallback:
    if gcampaxFromBundle
    then let
      uuid = "${name}@gnome-shell-extensions.gcampax.github.com";
      base = pkgs.gnome-shell-extensions;
    in
      pkgs.runCommand "gnome-shell-extension-${name}-${base.version}" {
        inherit (base) meta;
        passthru.extensionUuid = uuid;
      } ''
        mkdir -p $out/share/gnome-shell/extensions
        # -L: schemas/ holds relative symlinks into share/gsettings-schemas, outside the copied directory.
        cp -rL ${base}/share/gnome-shell/extensions/${uuid} $out/share/gnome-shell/extensions/
      ''
    else fallback;

  # GNOME caps the right panel box at half the bar, and with every indicator
  # there the network figures got squeezed into "0.1 …". Upstream always adds
  # the monitor to the right box, so place it in the left one, right after the
  # hidden Activities button. Upstream also gives every stat 6px of side
  # padding and a 3em label; tighten those too. Both edits rewrite a
  # copy instead of overriding the package, which would rebuild all of
  # gnome-shell-extensions.
  compactSystemMonitor = let
    base = gcampaxExtension "system-monitor" pkgs.gnomeExtensions.system-monitor;
  in
    pkgs.runCommand "${base.name}-compact" {
      inherit (base) meta;
      passthru = base.passthru or {} // {inherit (base) extensionUuid;};
    } ''
      cp -r ${base} $out
      chmod -R u+w $out
      dir=$out/share/gnome-shell/extensions/${base.extensionUuid}
      substituteInPlace $dir/extension.js \
        --replace-fail "Main.panel.addToStatusArea(this.uuid, this._indicator);" \
          "Main.panel.addToStatusArea(this.uuid, this._indicator, 1, 'left');"
      css=$dir/stylesheet.css
      substituteInPlace $css \
        --replace-fail "padding: 0 6px;" "padding: 0 3px;" \
        --replace-fail "min-width: 3.0em;" "min-width: 2.2em;"
      cat >>$css <<'EOF'

      /* Keep the icon from touching its number now that sections sit closer. */
      .system-monitor-stat-section-label {margin-left: 0.25em;}
      EOF
    '';

  # Super+P "Join Displays" otherwise puts the primary HDMI monitor left of
  # the laptop; see stored-display-switcher/extension.js.
  storedDisplaySwitcher = let
    uuid = "stored-display-switcher@sebastian";
  in
    pkgs.runCommand "gnome-shell-extension-stored-display-switcher" {
      passthru.extensionUuid = uuid;
    } ''
      install -Dm644 -t $out/share/gnome-shell/extensions/${uuid} ${./stored-display-switcher}/*
    '';
in {
  inherit
    gcampaxFromBundle
    gcampaxExtension
    compactSystemMonitor
    storedDisplaySwitcher
    ;
}
