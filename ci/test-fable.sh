#!/usr/bin/env bash
# Clone the latest Fable into ./Fable and run one of its test suites.
# Run it inside the development shell: ci/test-fable.sh <target>
set -euo pipefail

target=$1

git clone --quiet --depth 1 https://github.com/fable-compiler/Fable Fable
cd Fable
echo "Fable revision: $(git rev-parse HEAD)"

if [ "$target" = versions ]; then
    # Fails if global.json asks for an SDK that the shell does not have.
    dotnet --version

    locked=$(grep -A1 '^name = "ruff"$' uv.lock | sed -n 's/^version = "\(.*\)"$/\1/p')
    provided=$(ruff --version | cut -d' ' -f2)
    echo "Ruff: $locked in uv.lock, $provided in the shell"
    [ "$locked" = "$provided" ]
else
    ./build.sh test "$target"
fi
