{
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    flake-parts.follows = "baskingspot/flake-parts";
    baskingspot = {
      url = "github:baskingspot/nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    inputs@{
      flake-parts,
      ...
    }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      imports = with inputs.baskingspot.flakeModules; [
        base
        shed
        docs
        zig."0.17"
      ];

      perSystem =
        {
          config,
          lib,
          pkgs,
          ...
        }:
        let
          # zigPackages and zigPackage, the package set and the derivation,
          # are in the org overlay.
          orgPkgs = pkgs.extend inputs.baskingspot.overlays.default;
          # OpenSSL 3.5 is the current LTS line; 3.6 went end of life
          # upstream on 2026-11-01 and nixpkgs removes it. The 4.1 line runs
          # beside it, because nixpkgs' plain `openssl` is still 3.5.
          openssl = pkgs.openssl_3_5;
          openssl4 = pkgs.openssl_4_1;
          # nixpkgs ships AWS-LC with a symbol prefix now; translate-c cannot
          # evaluate BORINGSSL_ADD_PREFIX aliases, so link the unprefixed build.
          awsLc = pkgs.aws-lc.override { symbolPrefix = null; };
          zig-tools = {
            zig = pkgs.zig_0_17;
          };
          boringsslPc = pkgs.writeTextDir "libcrypto.pc" ''
            prefix=${pkgs.boringssl.dev}
            exec_prefix=${pkgs.boringssl}
            libdir=${pkgs.boringssl}/lib
            includedir=${pkgs.boringssl.dev}/include

            Name: libcrypto
            Description: BoringSSL libcrypto
            Version: ${pkgs.boringssl.version}
            Libs: -L''${libdir} -lcrypto
            Cflags: -I''${includedir}
          '';
          commonHook = ''
            unset NIX_CFLAGS_COMPILE
            unset PKG_CONFIG_PATH
            unset ZIG_LOCAL_CACHE_DIR
            unset ZIG_GLOBAL_CACHE_DIR
            export ZIG_LOCAL_CACHE_DIR=.zig-cache/${zig-tools.zig.version}
            export ZIG_GLOBAL_CACHE_DIR="''${XDG_CACHE_HOME:-$HOME/.cache}/zig/${zig-tools.zig.version}"
            mkdir -p "$ZIG_GLOBAL_CACHE_DIR/tmp"
            export CRYPTO_OPENSSL_PKG_CONFIG_PATH=${openssl.dev}/lib/pkgconfig
            export CRYPTO_OPENSSL4_PKG_CONFIG_PATH=${openssl4.dev}/lib/pkgconfig
            export CRYPTO_AWS_LC_PKG_CONFIG_PATH=${awsLc.dev}/lib/pkgconfig
            export CRYPTO_BORINGSSL_PKG_CONFIG_PATH=${boringsslPc}
            export SSL_CERT_FILE=${pkgs.cacert}/etc/ssl/certs/ca-bundle.crt
          '';
          backendShell =
            {
              name,
              pkgConfigPath,
              packages,
            }:
            pkgs.mkShell {
              inherit name;
              inputsFrom = [
                config.devShells.base
                config.devShells.docs
                config.devShells."zig-0-17"
              ];
              packages =
                packages
                ++ [
                  pkgs.pkg-config
                  pkgs.python3
                  pkgs.ruff
                  pkgs.ty
                  pkgs.llvmPackages.bintools-unwrapped
                ]
                ++ lib.optionals pkgs.stdenv.hostPlatform.isLinux [ pkgs.valgrind ];
              shellHook = ''
                ${commonHook}
                export PKG_CONFIG_PATH=${pkgConfigPath}''${PKG_CONFIG_PATH:+:''${PKG_CONFIG_PATH}}
              '';
            };
          opensslShell = backendShell {
            name = "crypto-openssl";
            pkgConfigPath = "${openssl.dev}/lib/pkgconfig";
            packages = [
              openssl.dev
              openssl.out
            ];
          };
        in
        {
          packages = rec {
            scute = orgPkgs.callPackage ./nix/package.nix { };
            default = scute;
          };

          devShells = {
            default = pkgs.mkShell {
              inputsFrom = [
                opensslShell
                config.devShells.shed
              ];
              # Only the default shell delegates the backend's caches to shed.
              shellHook = ''
                case "''${SHED_DISABLE:-}" in
                  1|true) ;;
                  *) unset ZIG_LOCAL_CACHE_DIR ZIG_GLOBAL_CACHE_DIR ;;
                esac
              '';
            };
            openssl = opensslShell;
            openssl-4 = backendShell {
              name = "crypto-openssl-4";
              pkgConfigPath = "${openssl4.dev}/lib/pkgconfig";
              packages = [
                openssl4.dev
                openssl4.out
              ];
            };
            aws-lc = backendShell {
              name = "crypto-aws-lc";
              pkgConfigPath = "${awsLc.dev}/lib/pkgconfig";
              packages = [
                awsLc.dev
                awsLc
              ];
            };
            boringssl = backendShell {
              name = "crypto-boringssl";
              pkgConfigPath = "${boringsslPc}";
              packages = [
                pkgs.boringssl.dev
                pkgs.boringssl
              ];
            };
          };
        };
    };
}
