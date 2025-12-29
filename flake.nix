{
  description = "Goose - An open source, extensible AI agent";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
    rust-overlay = {
      url = "github:oxalica/rust-overlay";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, flake-utils, rust-overlay }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        overlays = [ (import rust-overlay) ];
        pkgs = import nixpkgs {
          inherit system overlays;
        };

        # Use the latest stable Rust toolchain
        rustToolchain = pkgs.rust-bin.stable.latest.default.override {
          extensions = [ "rust-src" "rust-analyzer" ];
        };

        # Platform-specific dependencies
        darwinDeps = with pkgs; lib.optionals stdenv.isDarwin [
          darwin.apple_sdk.frameworks.Security
          darwin.apple_sdk.frameworks.CoreServices
          darwin.apple_sdk.frameworks.SystemConfiguration
          libiconv
        ];

        # Common build inputs
        buildInputs = with pkgs; [
          openssl
          pkg-config
          xorg.libxcb
        ] ++ darwinDeps;

        nativeBuildInputs = with pkgs; [
          pkg-config
          rustToolchain
        ];

      in
      {
        packages = {
          goose = pkgs.rustPlatform.buildRustPackage rec {
            pname = "goose";
            version = "1.18.0";

            src = pkgs.fetchFromGitHub {
              owner = "block";
              repo = "goose";
              rev = "v${version}";
              hash = "sha256-KlRBYklg5Rzi+gGr9IDnF9d8L+m2O+sLP/9dWaI5bCg=";
            };

            cargoHash = "sha256-nFdQeew6XXwd0Chq+GNJYcxZ2N6e5kYfG2KEbjI3qhc=";

            inherit buildInputs nativeBuildInputs;

            # Enable all features or specify required ones
            # cargoFlags = [ "--features" "feature1,feature2" ];

            # Skip tests that require network access or are flaky
            doCheck = false;

            # Additional environment variables if needed
            # OPENSSL_NO_VENDOR = 1;

            meta = with pkgs.lib; {
              description = "An open source, extensible AI agent that goes beyond code suggestions";
              longDescription = ''
                Goose is an AI-powered developer tool that can install, execute, edit, and test
                with any LLM. It's designed to operate seamlessly on your local machine and can
                automate complex development tasks from start to finish.
              '';
              homepage = "https://github.com/block/goose";
              changelog = "https://github.com/block/goose/releases/tag/v${version}";
              license = licenses.asl20;
              maintainers = with maintainers; [ ]; # Add your maintainer info here
              platforms = platforms.unix;
              mainProgram = "goose";
            };
          };

          default = self.packages.${system}.goose;
        };

        # Development shell with additional tools
        devShells.default = pkgs.mkShell {
          inherit buildInputs;

          nativeBuildInputs = nativeBuildInputs ++ (with pkgs; [
            cargo-edit
            cargo-watch
            cargo-audit
            cargo-outdated
            rust-analyzer
          ]);

          shellHook = ''
            echo "Goose development environment"
            echo "Rust version: $(rustc --version)"
            echo "Cargo version: $(cargo --version)"
            echo ""
            echo "Available commands:"
            echo "  cargo build    - Build the project"
            echo "  cargo test     - Run tests"
            echo "  cargo run      - Run goose"
            echo "  cargo clippy   - Run linter"
            echo "  cargo fmt      - Format code"
          '';
        };

        # Formatter for 'nix fmt'
        formatter = pkgs.nixpkgs-fmt;

        # Checks for 'nix flake check'
        checks = {
          # Build check
          build = self.packages.${system}.goose;

          # Formatting check
          formatting = pkgs.runCommand "check-formatting" {
            nativeBuildInputs = [ pkgs.nixpkgs-fmt ];
          } ''
            cd ${self}
            nixpkgs-fmt --check flake.nix
            touch $out
          '';
        };

        # Apps for 'nix run'
        apps = {
          goose = flake-utils.lib.mkApp {
            drv = self.packages.${system}.goose;
          };
          default = self.apps.${system}.goose;
        };
      }
    ) // {
      # Overlay for use in other flakes
      overlays.default = final: prev: {
        goose = self.packages.${final.system}.goose;
      };

      # NixOS module (optional, for system-wide installation)
      nixosModules.default = { config, lib, pkgs, ... }:
        with lib;
        let
          cfg = config.programs.goose;
        in
        {
          options.programs.goose = {
            enable = mkEnableOption "Goose AI agent";
            package = mkOption {
              type = types.package;
              default = self.packages.${pkgs.system}.goose;
              defaultText = literalExpression "goose";
              description = "The goose package to use.";
            };
          };

          config = mkIf cfg.enable {
            environment.systemPackages = [ cfg.package ];
          };
        };

      # Home Manager module (optional, for user installation)
      homeManagerModules.default = { config, lib, pkgs, ... }:
        with lib;
        let
          cfg = config.programs.goose;
        in
        {
          options.programs.goose = {
            enable = mkEnableOption "Goose AI agent";
            package = mkOption {
              type = types.package;
              default = self.packages.${pkgs.system}.goose;
              defaultText = literalExpression "goose";
              description = "The goose package to use.";
            };
          };

          config = mkIf cfg.enable {
            home.packages = [ cfg.package ];
          };
        };
    };
}
