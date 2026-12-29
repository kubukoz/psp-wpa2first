{
  description = "PSP plugin: prefer WPA2 on mixed WPA/WPA2 networks";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { nixpkgs, ... }:
    let
      system = "aarch64-darwin";
      pkgs = nixpkgs.legacyPackages.${system};
      pspdev = pkgs.callPackage ./nix/pspdev.nix { };
      wpa2first = pkgs.stdenvNoCC.mkDerivation {
        pname = "wpa2first";
        version = "0.1.0";
        src = pkgs.lib.fileset.toSource {
          root = ./.;
          fileset = pkgs.lib.fileset.unions [ ./main.c ./Makefile ];
        };
        nativeBuildInputs = [ pspdev ];
        # Laid out like a memory stick.
        installPhase = "install -Dm644 build/wpa2first.prx $out/seplugins/wpa2first.prx";
        dontFixup = true;
      };
    in
    {
      packages.${system} = { default = wpa2first; inherit wpa2first pspdev; };
      devShells.${system}.default = pkgs.mkShellNoCC {
        packages = [ pspdev ];
        PSPDEV = pspdev;
      };
    };
}
