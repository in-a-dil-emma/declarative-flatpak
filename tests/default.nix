let
  inputs = import ../npins;
  pkgs = import inputs.nixpkgs { };
  inherit (pkgs) linkFarm;
  inherit (pkgs.testers) runNixOSTest;
in
linkFarm "declarative-flatpak-tests" {
  graphical = runNixOSTest ./graphical.nix;
  standard = runNixOSTest ./standard.nix;
  exotic = runNixOSTest ./exotic.nix;
  delay = linkFarm "delay-tests" {
    yes = runNixOSTest ./with-delay.nix;
    no = runNixOSTest ./no-delay.nix;
  };
}
