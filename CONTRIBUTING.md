# Contributing to goose-flake

Thank you for your interest in contributing to the Goose Nix Flake! This document provides guidelines and instructions for contributing.

## Getting Started

### Prerequisites

- Nix with flakes enabled
- Git
- Basic understanding of Nix flakes and the Nix package manager

### Setting Up Your Development Environment

1. Fork and clone the repository:
   ```bash
   git clone https://github.com/yourusername/goose-flake.git
   cd goose-flake
   ```

2. Enter the development shell:
   ```bash
   nix develop
   ```

## Making Changes

### Updating Goose Version

When a new version of Goose is released:

1. Update the `version` field in `flake.nix`
2. Update the git revision tag to match: `rev = "v${version}";`
3. Calculate the new source hash:
   ```bash
   nix-prefetch-url --unpack https://github.com/block/goose/archive/refs/tags/vX.Y.Z.tar.gz
   nix-hash --to-sri --type sha256 <hash-from-above>
   ```
4. Update the `hash` field in `flake.nix`
5. Attempt to build to get the new cargo hash:
   ```bash
   nix build .#goose
   ```
6. Update the `cargoHash` field with the hash from the error message
7. Build again to verify it works
8. Update the version in `README.md` if it's mentioned

### Adding Dependencies

If Goose adds new system dependencies:

1. Add them to `buildInputs` in `flake.nix`
2. For platform-specific dependencies:
   - Linux: Add to `buildInputs` directly
   - macOS: Add to `darwinDeps`
3. Test on both platforms if possible

### Code Style

- Format Nix code with `nixpkgs-fmt`:
  ```bash
  nix fmt
  ```
- Follow existing code structure and conventions
- Keep expressions clean and well-commented

## Testing

Before submitting a pull request:

1. Build the package:
   ```bash
   nix build .#goose
   ```

2. Test the binary:
   ```bash
   ./result/bin/goose --version
   ./result/bin/goose --help
   ```

3. Run flake checks:
   ```bash
   nix flake check
   ```

4. Test on different systems if possible:
   - x86_64-linux
   - aarch64-linux
   - x86_64-darwin
   - aarch64-darwin

## Submitting Changes

### Pull Request Process

1. Create a new branch for your changes:
   ```bash
   git checkout -b feature/your-feature-name
   ```

2. Make your changes and commit them:
   ```bash
   git add .
   git commit -m "Description of your changes"
   ```

3. Push to your fork:
   ```bash
   git push origin feature/your-feature-name
   ```

4. Open a Pull Request on GitHub

### Pull Request Guidelines

- Provide a clear description of the changes
- Reference any related issues
- Include testing details
- Update documentation as needed
- Ensure all checks pass

### Commit Message Format

Use clear, descriptive commit messages:

```
<type>: <subject>

<body>

<footer>
```

Types:
- `feat`: New feature
- `fix`: Bug fix
- `docs`: Documentation changes
- `style`: Formatting changes
- `refactor`: Code restructuring
- `test`: Test additions or changes
- `chore`: Maintenance tasks

Example:
```
feat: update goose to version 1.18.0

- Updated version field
- Recalculated source and cargo hashes
- Tested on x86_64-linux

Closes #42
```

## Code Review

All submissions require review. We use GitHub pull requests for this purpose. Reviewers will check:

- Code quality and style
- Testing completeness
- Documentation updates
- Compatibility across platforms

## Community Guidelines

### Code of Conduct

- Be respectful and inclusive
- Welcome newcomers
- Focus on constructive feedback
- Help others learn

### Getting Help

- Open an issue for bugs or feature requests
- Use discussions for questions
- Check existing issues before creating new ones

## Development Tips

### Quick Testing

Test without installing:
```bash
nix run .#goose -- --version
```

### Building for Different Platforms

Build for a specific system:
```bash
nix build .#packages.x86_64-linux.goose
```

### Debugging Build Issues

Use verbose output:
```bash
nix build .#goose --show-trace --verbose
```

### Updating Dependencies

Update flake inputs:
```bash
nix flake update
```

Update specific input:
```bash
nix flake lock --update-input nixpkgs
```

## Release Process

For maintainers releasing new versions:

1. Update version in `flake.nix`
2. Update hashes
3. Test thoroughly
4. Update `README.md` changelog section
5. Create a git tag: `git tag -a vX.Y.Z -m "Release X.Y.Z"`
6. Push tag: `git push origin vX.Y.Z`
7. Create GitHub release with notes

## Resources

- [Nix Flakes Documentation](https://nixos.wiki/wiki/Flakes)
- [Nixpkgs Manual](https://nixos.org/manual/nixpkgs/stable/)
- [Goose GitHub Repository](https://github.com/block/goose)
- [Rust in Nixpkgs](https://nixos.org/manual/nixpkgs/stable/#rust)

## Questions?

If you have questions not covered here:
- Open a GitHub discussion
- Check existing issues
- Reach out to maintainers

Thank you for contributing!
