{
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/3ec636362e1816bc2f0888fa0fa2c69f1bc9e504";
    flake-parts.follows = "baskingspot/flake-parts";
    baskingspot = {
      url = "github:baskingspot/nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    mattware = {
      url = "github:mattrobenolt/nixpkgs/488532ddc011f43508a593c088ed47440ea13fa5";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    inputs@{
      flake-parts,
      nixpkgs,
      mattware,
      ...
    }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      imports = with inputs.baskingspot.flakeModules; [
        base
        zig."0.17"
      ];

      perSystem =
        {
          system,
          config,
          ...
        }:
        let
          pkgs = import nixpkgs {
            inherit system;
            overlays = [ mattware.overlays.default ];
          };
          openssl = pkgs.openssl_3_6;
          zig-tools = {
            zig = pkgs.zig_0_17;
          };
          boringsslPc = pkgs.symlinkJoin {
            name = "boringssl-pkgconfig";
            paths = [
              (pkgs.writeTextDir "libcrypto.pc" ''
                prefix=${pkgs.boringssl.dev}
                exec_prefix=${pkgs.boringssl}
                libdir=${pkgs.boringssl}/lib
                includedir=${pkgs.boringssl.dev}/include

                Name: libcrypto
                Description: BoringSSL libcrypto
                Version: ${pkgs.boringssl.version}
                Libs: -L''${libdir} -lcrypto
                Cflags: -I''${includedir}
              '')
              (pkgs.writeTextDir "libssl.pc" ''
                prefix=${pkgs.boringssl.dev}
                exec_prefix=${pkgs.boringssl}
                libdir=${pkgs.boringssl}/lib
                includedir=${pkgs.boringssl.dev}/include

                Name: libssl
                Description: BoringSSL libssl
                Version: ${pkgs.boringssl.version}
                Libs: -L''${libdir} -lssl
                Cflags: -I''${includedir}
              '')
            ];
          };
          commonHook = ''
            unset NIX_CFLAGS_COMPILE
            unset PKG_CONFIG_PATH
            unset ZIG_LOCAL_CACHE_DIR
            unset ZIG_GLOBAL_CACHE_DIR
            export ZIG_LOCAL_CACHE_DIR=.zig-cache/${zig-tools.zig.version}
            export ZIG_GLOBAL_CACHE_DIR="''${XDG_CACHE_HOME:-$HOME/.cache}/zig/${zig-tools.zig.version}"
            mkdir -p "$ZIG_GLOBAL_CACHE_DIR/tmp"
            export TLS_OPENSSL_PKG_CONFIG_PATH=${openssl.dev}/lib/pkgconfig
            export TLS_OPENSSL_LIB_DIR=${openssl.out}/lib
            export TLS_AWS_LC_PKG_CONFIG_PATH=${pkgs.aws-lc.dev}/lib/pkgconfig
            export TLS_AWS_LC_LIB_DIR=${pkgs.aws-lc}/lib
            export TLS_BORINGSSL_PKG_CONFIG_PATH=${boringsslPc}
            export TLS_BORINGSSL_LIB_DIR=${pkgs.boringssl}/lib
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
                config.devShells."zig-0-17"
              ];
              packages = packages ++ [
                config.packages."ziglint-0-17"
                pkgs.pkg-config
              ];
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
          devShells = {
            default = opensslShell;
            openssl = opensslShell;
            aws-lc = backendShell {
              name = "crypto-aws-lc";
              pkgConfigPath = "${pkgs.aws-lc.dev}/lib/pkgconfig";
              packages = [
                pkgs.aws-lc.dev
                pkgs.aws-lc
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
