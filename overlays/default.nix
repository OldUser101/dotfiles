{ system, inputs, ... }:

let
  mkInputPair = name: {
    inherit name;
    input = name;
  };

  mkDefaultOverlays =
    xs: builtins.map (x: (_: _: { ${x.name} = inputs.${x.input}.packages.${system}.default; })) xs;
in
[
  (import ./mpv.nix)
  (import ./kak-jj.nix)
  (import ./wl-clipboard-kak.nix)
  (import ./sidetree.nix)
  (import ./rbdoom-3-bfg.nix)
  (import ./niko-cursors.nix)
  (import ./miku-cursor-linux.nix)
  (import ./zandronum.nix)
  (import ./way-edges.nix { inherit system inputs; })
]
++ (mkDefaultOverlays [
  (mkInputPair "lic")
  (mkInputPair "nlock")
  (mkInputPair "nqdc")
])
