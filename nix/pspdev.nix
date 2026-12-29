# The prebuilt PSP toolchain (psp-gcc, PSPSDK, EBOOT packing tools) from pspdev's releases.
{ lib, stdenvNoCC, fetchurl, cctools, darwin, file, gmp, mpfr, libmpc, zstd, libusb1 }:

let
  # The release links to these through Homebrew's paths.
  libs = lib.makeLibraryPath [ gmp mpfr libmpc zstd libusb1 ];
in

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "pspdev";
  version = "20261203";

  src = fetchurl {
    url = "https://github.com/pspdev/pspdev/releases/download/v${finalAttrs.version}/pspdev-macos-latest-arm64.tar.gz";
    hash = "sha256-MNXxSISZWdff5btyhGw7NEn8ou4c/XqK+RHf7AX7XQo=";
  };

  nativeBuildInputs = [ cctools darwin.sigtool file ];

  dontConfigure = true;
  dontBuild = true;
  # The archives contain MIPS objects, which the host's tools would mangle.
  dontStrip = true;
  dontPatchShebangs = true;

  installPhase = ''
    runHook preInstall
    mkdir -p $out
    cp -R . $out/
    # The bundled package manager can't write to the store.
    rm -rf $out/share/pacman $out/bin/psp-pacman $out/bin/psp-makepkg

    find $out/bin $out/psp/bin $out/libexec -type f -perm -u+x | while read -r bin; do
      case "$(file -b "$bin")" in Mach-O*) ;; *) continue ;; esac
      args=()
      for old in $(otool -L "$bin" | awk '$1 ~ "^/opt/homebrew/" { print $1 }'); do
        new=""
        for dir in $(echo ${libs} | tr : ' '); do
          if [ -e "$dir/$(basename "$old")" ]; then new="$dir/$(basename "$old")"; fi
        done
        [ -n "$new" ] || { echo "no replacement for $old in $bin" >&2; exit 1; }
        # The binaries have no room for longer paths, so keep the library next to them.
        ln -sf "$new" "$(dirname "$bin")/$(basename "$old")"
        args+=(-change "$old" "@loader_path/$(basename "$old")")
      done
      if [ ''${#args[@]} -gt 0 ]; then
        install_name_tool "''${args[@]}" "$bin"
        codesign -f -s - "$bin"
      fi
    done
    runHook postInstall
  '';

  doInstallCheck = true;
  installCheckPhase = ''
    echo 'int main(void) { return 0; }' > t.c
    $out/bin/psp-gcc -c t.c -o t.o
  '';

  meta = {
    description = "PlayStation Portable toolchain and SDK";
    homepage = "https://github.com/pspdev/pspdev";
    platforms = [ "aarch64-darwin" ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
})
