# Zig 0.15.2 for Windows 7 SP1 x64

非官方原生源码构建，使用 Zig 自带的 x86_64 后端。仓库保存相对上游的补丁，编译好的便携包见 [Releases](https://github.com/revesis/zig-win7/releases)。

## 安装

下载 `zig-0.15.2-win7-x64-native.zip`，对照 `SHA256SUMS` 校验，解压到 `C:\`。将 `C:\zig-win7-native` 加入 PATH，重新打开终端。在本仓库目录运行：

```cmd
where zig
zig version
zig run hello.zig
```

Win7 SP1 x64 实机验证了 `zig init` 生成项目的 `zig build`、`zig build run` 和 `zig build test`。编译器仅导入系统 DLL，不需要 `z7dll.dll`。请保留 `lib` 和 `compiler_rt.dll`；分发生成的程序时可能需要将 `compiler_rt.dll` 放在程序旁边。

**限制：** 此实验版不含 LLVM、Clang 和 LLD，不支持 Windows 多线程目标、`zig cc` 或 PDB 输出。没有运行完整的 Zig 上游测试套件。

## 从上游源码构建

使用 Git for Windows 的 Bash，在可运行官方 Zig 0.15.2 x64 的 Windows 构建机上操作。先将官方编译器加入 PATH（不能用本发行版作为 LLVM 引导工具）。从本仓库根目录开始：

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

`win7.patch` 修改 Windows 最低目标版本、时间函数、线程等待/唤醒和无 LLVM 的 COFF 导入处理。`native-pdb.patch` 仅用于随包标准库，避免安装不存在的 PDB。发布包以官方 0.15.2 Windows 发行版的 `lib` 为基础替换上述标准库文件；从源码直接复制的 `lib` 文件集可能有所不同。

上游：[Zig](https://codeberg.org/ziglang/zig) · [MIT 许可证](LICENSE)
