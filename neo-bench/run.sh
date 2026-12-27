#!/bin/bash
set -e
if ! command -v dotnet >/dev/null; then
  curl -sSL https://dot.net/v1/dotnet-install.sh -o /tmp/dotnet-install.sh
  bash /tmp/dotnet-install.sh --channel 10.0 --install-dir "$HOME/.dotnet"
  export PATH="$HOME/.dotnet:$PATH"
fi
cd /tmp
[ -d neo ] || git clone --depth 1 https://github.com/neo-project/neo.git neo
cp /workspaces/freeday-lab/neo-bench/UT_CW1_Bench.cs /tmp/neo/tests/Neo.UnitTests/SmartContract/UT_CW1_Bench.cs
cd /tmp/neo
dotnet --version
dotnet test tests/Neo.UnitTests/Neo.UnitTests.csproj -c Release --filter "FullyQualifiedName~UT_CW1_Bench" --nologo --logger "console;verbosity=detailed" 2>&1 | tail -30
