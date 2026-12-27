{
  description = "Development shell for the Fable compiler";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

  outputs = { nixpkgs, ... }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};

      # global.json selects SDK 11. SDK 10 provides the runtime for the net10.0
      # projects, and an apphost template patched to start on NixOS.
      dotnet = with pkgs.dotnetCorePackages;
        combinePackages [ sdk_11_0-bin sdk_10_0-bin ];
      dotnetRoot = "${dotnet}/share/dotnet";

      # Same OTP major version as CI.
      beam = pkgs.beam.packages.erlang_27;
    in {
      devShells.${system}.default = pkgs.mkShell {
        packages = [
          dotnet
          pkgs.git

          # JavaScript / TypeScript
          pkgs.nodejs_26

          # Python (also needs the Rust toolchain, for fable-library-core)
          pkgs.python313
          pkgs.uv
          # The ruff that uv installs from PyPI does not start on NixOS without
          # nix-ld. `uv run ruff` then falls back to this one.
          pkgs.ruff

          # Rust
          pkgs.cargo
          pkgs.rustc
          pkgs.rustfmt

          # Dart
          pkgs.dart

          # Erlang/BEAM
          beam.erlang
          beam.rebar3
        ];

        DOTNET_ROOT = dotnetRoot;

        # The SDK resolves symlinks and would only see the SDK 11 store path.
        # Point it, and the executables it builds, at the combined directory.
        DOTNET_ROOT_X64 = dotnetRoot;
        NetCoreTargetingPackRoot = "${dotnetRoot}/packs";

        # The Python builds that uv downloads do not start on NixOS without
        # nix-ld, so use the one from this shell.
        UV_PYTHON = pkgs.python313.interpreter;
        UV_PYTHON_DOWNLOADS = "never";
      };
    };
}
