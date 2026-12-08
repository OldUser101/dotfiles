{ system, inputs, ... }:

[
  (import ./mpv.nix)
  (import ./kak-jj.nix)
  (import ./wl-clipboard-kak.nix)
  (import ./sidetree.nix)
  (import ./rbdoom-3-bfg.nix)
  (import ./niko-cursors.nix)
  (import ./miku-cursor-linux.nix)
  (import ./zandronum.nix)
  (import ./lic.nix { inherit system inputs; })
  (import ./nlock.nix { inherit system inputs; })
  (import ./way-edges.nix { inherit system inputs; })
]
