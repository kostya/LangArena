#!/usr/bin/env bash
set -e

# docker images --format '{{.Repository}}:{{.Tag}}' | grep '^langarena:' | xargs -r docker rmi -f

docker compose build --provenance=false base
docker compose build --provenance=false base_clang base_gcc nodejs ldc dotnet
docker compose build --provenance=false java graalvm rust golang

docker compose build --provenance=false crystal zig clang_c kotlin-graalvm
docker compose build --provenance=false cppgm fsharp gcc_cpp
docker compose build --provenance=false java_ea kotlin typescript typescript-deno clang_cpp
docker compose build --provenance=false typescript-bun dmd v_gcc v_clang gossamer
docker compose build --provenance=false goose_clang goose_gcc goose_go julia nim_gcc
docker compose build --provenance=false nim_clang nim_nlvm gcc_c pypy odin
docker compose build --provenance=false c3 scala scala-graalvm cproc mycc
docker compose build --provenance=false ruby4 truffleruby_jvm spinel_clang php mojo blood
docker compose build --provenance=false rust_wasm swift dart
docker compose build --provenance=false 
