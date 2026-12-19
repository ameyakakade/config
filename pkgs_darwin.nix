{
  pkgs,
  npmpd,
  lib,
  ...
}:
{
  environment.systemPackages =
    [
      pkgs.opam
      npmpd
    ];
}
