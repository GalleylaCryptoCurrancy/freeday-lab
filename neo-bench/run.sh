#!/bin/bash
set -e
cd /tmp
[ -d neo ] || git clone --depth 1 https://github.com/neo-project/neo.git neo
cp ~/neo-bench/UT_CW1_Bench.cs /tmp/neo/tests/Neo.UnitTests/SmartContract/UT_CW1_Bench.cs 2>/dev/null || cp /workspaces/freeday-lab/neo-bench/UT_CW1_Bench.cs /tmp/neo/tests/Neo.UnitTests/SmartContract/UT_CW1_Bench.cs
cd /tmp/neo
dotnet --version
dotnet test tests/Neo.UnitTests/Neo.UnitTests.csproj -c Release --filter "FullyQualifiedName~UT_CW1_Bench" --nologo --logger "console;verbosity=detailed" 2>&1 | tail -30
