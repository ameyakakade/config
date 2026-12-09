{
  pkgs,
  npmpd,
  lib,
  ...
}:
{
  environment.systemPackages =
    [
      pkgs.aerospace
      pkgs.autoraise
      pkgs.opam
      npmpd
    ];
}
