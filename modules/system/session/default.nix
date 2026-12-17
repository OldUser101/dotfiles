{
  pkgs,
  lib,
  util,
  modulesPath,
  config,
}:
{
  greetd ? null,
  ngreet ? null,
}:
lib.mkMerge [
  (
    if (greetd != null) then
      (
        (import ./greetd {
          inherit
            pkgs
            lib
            util
            modulesPath
            config
            ;
        })
          greetd
      )
    else
      { }
  )
  (
    if (ngreet != null) then
      (
        (import ./ngreet {
          inherit
            pkgs
            lib
            util
            modulesPath
            config
            ;
        })
          ngreet
      )
    else
      { }
  )
]
