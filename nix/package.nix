# The scute package for `nix run github:baskingspot/crypto`. The Zig
# dependencies are one directory from the shared `zigPackages` fixed-output
# derivation: `zig build --fetch=all` assembles it, and one hash covers every
# dependency. `just nix-hash` prints the new hash after a bump.
{
  lib,
  zig_0_17,
  zigPackages,
  zigPackage,
}:
let
  packageSet = zigPackages {
    zig = zig_0_17;
    src = lib.fileset.toSource {
      root = ../.;
      fileset = lib.fileset.unions [
        ../build.zig
        ../build.zig.zon
      ];
    };
    hash = "sha256-3QW1weHPhJd+jtSe1VZPloO6rqAzFLLtThYBb6wD9tc=";
  };
in
zigPackage {
  pname = "scute";
  src = lib.fileset.toSource {
    root = ../.;
    fileset = lib.fileset.unions [
      ../build.zig
      ../build.zig.zon
      ../docs/examples
      ../LICENSE
      ../LICENSE-ZIG
      ../THIRD_PARTY.md
      ../src
    ];
  };
  zig = zig_0_17;
  inherit packageSet;
  zigBuildFlags = [ "-Doptimize=fast" ];
  postInstall = ''
    install -Dm644 LICENSE "$out/share/doc/scute/LICENSE"
    install -Dm644 LICENSE-ZIG "$out/share/doc/scute/LICENSE-ZIG"
    install -Dm644 THIRD_PARTY.md "$out/share/doc/scute/THIRD_PARTY.md"
  '';
  meta = {
    description = "OpenSSL-inspired command-line tool for the baskingspot crypto primitives";
    homepage = "https://github.com/baskingspot/crypto";
    license = [
      lib.licenses.asl20
      lib.licenses.bsd3
      lib.licenses.isc
      lib.licenses.mit
      lib.licenses.mit0
    ];
    mainProgram = "scute";
  };
}
