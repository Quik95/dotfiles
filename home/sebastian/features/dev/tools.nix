{pkgs, ...}: {
  home.packages = with pkgs; [
    fselect
    just
    kondo
    mask
    mprocs
    powershell
    tokei
  ];
}
