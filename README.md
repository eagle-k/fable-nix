# fable-nix

[![Test](https://github.com/eagle-k/fable-nix/actions/workflows/test.yml/badge.svg)](https://github.com/eagle-k/fable-nix/actions/workflows/test.yml)

A Nix development shell for working on the [Fable](https://github.com/fable-compiler/Fable) compiler, including on NixOS without nix-ld.

It provides .NET SDK 11 with the .NET 10 runtime, Node.js 26, Python 3.13 with uv, Rust, Dart, and Erlang/OTP 27 with rebar3. This is a personal project, not an official part of Fable.

## Usage

You need Nix with flakes enabled, and [direnv](https://direnv.net/) (ideally with [nix-direnv](https://github.com/nix-community/nix-direnv)).

Clone Fable inside this repository, where Git ignores it:

```bash
git clone https://github.com/eagle-k/fable-nix
cd fable-nix
git clone https://github.com/fable-compiler/Fable
direnv allow
cd Fable
./build.sh test javascript
```

To use the shell with a Fable clone you already have, run this inside that clone. It appends to `.envrc`, so any settings you already have there are kept:

```bash
echo 'use flake github:eagle-k/fable-nix' >> .envrc
printf '.envrc\n.direnv/\n' >> "$(git rev-parse --git-path info/exclude)"
direnv allow
```

Without direnv, run `nix develop github:eagle-k/fable-nix`.

## Worktrees

To work on several Fable branches at once, create the worktrees in `worktrees/`, which Git ignores here. The shell applies to them without further setup. From the `Fable` directory:

```bash
git worktree add ../worktrees/my-branch -b my-branch
cd ../worktrees/my-branch
dotnet tool restore
dotnet husky install --allow-roll-forward
```

The last two commands set up Fable's commit hooks. Without them, commits in a new worktree fail.

Each worktree has its own build output and dependencies, so its first build is a full one.

## Status

Only `x86_64-linux` is supported.

Every week, CI runs the test suites from Fable's `main` branch in a container that, like NixOS without nix-ld, has no `/lib64` loader.

Tested on 2026-12-27 with Fable [`b21782613`](https://github.com/fable-compiler/Fable/commit/b21782613a2fa353ec1fe155e08be2f8f8cd2615), with `/lib64` hidden so that nix-ld could not help. The JavaScript, TypeScript, Python, Rust, Dart, BEAM, integration and standalone tests passed. PHP, the optional Rust features and other Python versions were not tested.

To reproduce the tested setup, check out that revision before running the tests. Starting from the `fable-nix` directory:

```bash
git clone https://github.com/fable-compiler/Fable
cd Fable
git switch --detach b21782613a2fa353ec1fe155e08be2f8f8cd2615
LC_ALL=C.UTF-8 ./build.sh test javascript
```

Replace `javascript` with `typescript`, `python`, `rust`, `dart`, `beam`, `integration` or `standalone` for the other tests. `LC_ALL` is set because some .NET tests at this revision fail in languages that FSharp.Core is translated into ([Fable#5520](https://github.com/fable-compiler/Fable/pull/5520)).

## Updating

After `nix flake update`, check that:

- `dotnet --version` works inside the Fable clone. Its `global.json` selects the SDK version.
- `ruff --version` matches the version in Fable's `uv.lock`. It is pinned in `flake.nix`, so `nix flake update` does not change it.
- `./build.sh test beam` passes. It starts executables built by the .NET SDK, which need the patched template from SDK 10.

## License

[MIT](LICENSE)
