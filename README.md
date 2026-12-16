# Zig 0.15.2 for Windows 7 SP1 x64

This unofficial build uses Zig's self-hosted x86_64 backend. This repository contains patches for upstream Zig. Download the portable build from [Releases](https://github.com/revesis/zig-win7/releases).

## Installation

1. Download `zig-0.15.2-win7-x64-native.zip` and verify its SHA-256 checksum against `SHA256SUMS`.
2. Extract the archive to `C:\` and add `C:\zig-win7-native` to `PATH`.
3. Open a new terminal and run the following commands from the root of this repository:

```cmd
where zig
zig version
zig run hello.zig
```

The compiler imports only Windows system DLLs and does not require `z7dll.dll`. Keep `lib` and `compiler_rt.dll` in the installation directory. When distributing a compiled program, you may need to include `compiler_rt.dll` alongside its executable.

## Limitations and testing

This experimental build omits LLVM, Clang, and LLD. It does not support multithreaded Windows targets, `zig cc`, or PDB output.

On Windows 7 SP1 x64, `zig build`, `zig build run`, and `zig build test` passed for a project created with `zig init`. The full upstream Zig test suite has not been run.

## Building from upstream source

Use Git Bash on a Windows machine that can run the official Zig 0.15.2 x64 compiler. Put the official compiler on `PATH` first. This release cannot serve as the LLVM-enabled bootstrap compiler. Start at the root of this repository:

```bash
set -e
zig version  # 0.15.2
git clone --depth 1 --branch 0.15.2 https://codeberg.org/ziglang/zig.git upstream
cd upstream
test "$(git rev-parse HEAD)" = e4cbd752c8c05f131051f8c873cff7823177d7d3
git apply ../win7.patch
export ZIG_LIB_DIR="$(pwd -W)/lib"
zig build -Dno-lib -Doptimize=ReleaseSmall -Dtarget=x86_64-windows.win7-gnu -Dstrip -j1
mkdir -p ../zig-win7-native
cp zig-out/bin/zig.exe LICENSE ../zig-win7-native/
zig build-lib lib/compiler_rt.zig -dynamic -O ReleaseSmall -fno-compiler-rt -fstrip -target x86_64-windows.win7-gnu -femit-bin=../zig-win7-native/compiler_rt.dll
git apply ../native-pdb.patch
cp -r lib ../zig-win7-native/
unset ZIG_LIB_DIR
```

- `win7.patch` lowers the minimum Windows target version and adapts timekeeping, thread synchronization, and COFF import handling without LLVM.
- `native-pdb.patch` prevents the bundled standard library from trying to install PDB files that the self-hosted linker does not produce.

The release archive uses the `lib` directory from the official Zig 0.15.2 Windows distribution with the patched standard library files applied. Copying `lib` directly from the source tree may produce a different set of files.

[Upstream Zig](https://codeberg.org/ziglang/zig) · [MIT License](LICENSE)
