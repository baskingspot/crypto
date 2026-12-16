# The scute package for `nix run github:baskingspot/crypto`. The Zig
# dependencies come from build.zig.zon.nix (`just zon2nix` regenerates it after
# a dependency bump), so the build needs no network.
#
# The version comes from build.zig.zon, which release-prep.py rewrites. If that
# line ever stops matching, this evaluation fails instead of shipping a stale
# version.
{
  lib,
  stdenv,
  callPackage,
  zig_0_17,
}:
let
  version = lib.head (
    builtins.match ''[ ]*\.version = "([^"]+)".*'' (
      lib.findFirst (line: lib.hasInfix ".version = " line) "" (
        lib.splitString "\n" (builtins.readFile ../build.zig.zon)
      )
    )
  );
  zigPackages = callPackage ../build.zig.zon.nix { };
in
stdenv.mkDerivation {
  pname = "scute";
  inherit version;
  src = lib.fileset.toSource {
    root = ../.;
    fileset = lib.fileset.unions [
      ../build.zig
      ../build.zig.zon
      ../docs/examples
      ../src
    ];
  };
  nativeBuildInputs = [ zig_0_17.hook ];
  zigBuildFlags = [
    "-Doptimize=fast"
    "--system"
    "${zigPackages}"
  ];
  meta = {
    description = "OpenSSL-inspired command-line tool for the baskingspot crypto primitives";
    homepage = "https://github.com/baskingspot/crypto";
    license = lib.licenses.asl20;
    mainProgram = "scute";
    platforms = lib.platforms.unix;
  };
}
