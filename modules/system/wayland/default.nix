{
  lib,
  ...
}:
{
  niri ? false,
}:
lib.mkMerge [
  (lib.mkIf niri {
    security.polkit.enable = true;
    programs.dconf.enable = true;
    programs.niri.enable = true;
    services.gnome.gnome-keyring.enable = false;
  })
]
