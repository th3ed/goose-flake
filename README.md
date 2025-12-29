# Goose Nix Flake

A Nix flake for [Goose](https://github.com/block/goose), an open source, extensible AI agent from Block.

## About Goose

Goose is an AI-powered developer tool that goes beyond code suggestions. It can install, execute, edit, and test with any LLM. Designed to operate seamlessly on your local machine, Goose can automate complex development tasks from start to finish.

## Features

- **Package**: Pre-built Goose binary ready to use
- **Development Shell**: Complete development environment with Rust toolchain and cargo tools
- **Cross-platform**: Supports Linux and macOS
- **NixOS Module**: System-wide installation support
- **Home Manager Module**: User-level installation support
- **Overlay**: Easy integration into other flakes

## Quick Start

### Try without installing

```bash
nix run github:yourusername/goose-flake
```

### Install to your profile

```bash
nix profile install github:yourusername/goose-flake
```

### Use in another flake

Add to your `flake.nix`:

```nix
{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    goose.url = "github:yourusername/goose-flake";
  };

  outputs = { self, nixpkgs, goose }: {
    # Use the overlay
    nixosConfigurations.yourhostname = nixpkgs.lib.nixosSystem {
      modules = [
        {
          nixpkgs.overlays = [ goose.overlays.default ];
          environment.systemPackages = [ pkgs.goose ];
        }
      ];
    };
  };
}
```

## Usage

### Running Goose

Once installed, run:

```bash
goose
```

For help:

```bash
goose --help
```

### Development

Enter the development shell:

```bash
nix develop
```

This provides a complete Rust development environment with:
- Rust stable toolchain
- `cargo-edit` - Manage dependencies
- `cargo-watch` - Auto-rebuild on changes
- `cargo-audit` - Security vulnerability scanning
- `cargo-outdated` - Check for outdated dependencies
- `rust-analyzer` - LSP support

Build the project:

```bash
nix build
```

Run tests:

```bash
nix develop -c cargo test
```

## NixOS Integration

### System-wide Installation

Add to your NixOS configuration:

```nix
{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    goose.url = "github:yourusername/goose-flake";
  };

  outputs = { self, nixpkgs, goose }: {
    nixosConfigurations.yourhostname = nixpkgs.lib.nixosSystem {
      modules = [
        goose.nixosModules.default
        {
          programs.goose.enable = true;
        }
      ];
    };
  };
}
```

### Home Manager Integration

Add to your Home Manager configuration:

```nix
{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    home-manager.url = "github:nix-community/home-manager";
    goose.url = "github:yourusername/goose-flake";
  };

  outputs = { self, nixpkgs, home-manager, goose }: {
    homeConfigurations.yourusername = home-manager.lib.homeManagerConfiguration {
      modules = [
        goose.homeManagerModules.default
        {
          programs.goose.enable = true;
        }
      ];
    };
  };
}
```

## Advanced Usage

### Using the Overlay

The flake provides an overlay that can be used in your own configurations:

```nix
{
  inputs.goose.url = "github:yourusername/goose-flake";

  outputs = { self, nixpkgs, goose }: {
    packages.x86_64-linux.default = with import nixpkgs {
      system = "x86_64-linux";
      overlays = [ goose.overlays.default ];
    }; buildEnv {
      name = "my-env";
      paths = [ goose ];
    };
  };
}
```

### Custom Package Build

You can customize the build by overriding attributes:

```nix
{
  packages.x86_64-linux.goose-custom =
    goose.packages.x86_64-linux.goose.override {
      # Add custom overrides here
    };
}
```

## Updating

To update to the latest version of Goose:

```bash
nix flake lock --update-input goose
```

## Building from Source

1. Clone this repository
2. Update the version in `flake.nix` if needed
3. Calculate the correct hashes:

```bash
# Get source hash
nix-prefetch-url --unpack https://github.com/block/goose/archive/v1.17.0.tar.gz

# Build and get cargo hash (it will fail and show the correct hash)
nix build .#goose 2>&1 | grep "got:"
```

4. Update the hashes in `flake.nix`
5. Build: `nix build`

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

### Guidelines

- Follow Nix best practices
- Test on both Linux and macOS if possible
- Update documentation for any new features
- Run `nix fmt` before committing
- Ensure `nix flake check` passes

## Maintenance

### Updating Goose Version

1. Check for new releases at https://github.com/block/goose/releases
2. Update the `version` field in `flake.nix`
3. Update the `hash` and `cargoHash` (see Building from Source)
4. Test the build
5. Update the changelog in this README

## Troubleshoading

### Build Failures

If the build fails due to missing dependencies, check the error message and add required packages to `buildInputs` or `nativeBuildInputs` in `flake.nix`.

### macOS Issues

On macOS, ensure you have the Xcode Command Line Tools installed:

```bash
xcode-select --install
```

### Hash Mismatches

If you get hash mismatch errors, the hashes in `flake.nix` need to be updated. See "Building from Source" section.

## License

This Nix flake is provided under the MIT License. Goose itself is licensed under Apache 2.0.

## Resources

- [Goose GitHub Repository](https://github.com/block/goose)
- [Goose Documentation](https://block.github.io/goose/)
- [Nix Flakes Documentation](https://nixos.wiki/wiki/Flakes)
- [Nixpkgs Manual](https://nixos.org/manual/nixpkgs/stable/)

## Acknowledgments

- [Block](https://block.xyz/) for creating Goose
- The NixOS community for the excellent tooling and documentation
