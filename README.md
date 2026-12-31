# Arctyx Studio

A **pure-Arctyx** IDE for editing, building, running, and debugging [Arctyx](https://github.com/Karutoh/Arctyx) programs on Linux, Windows, and macOS.

Almost the entire application is written in Arctyx. Platform windowing uses the native API for each OS. DWARF source mapping is read in Arctyx. macOS windowing and dialogs call Cocoa from Arctyx.

## Features

- **Editor** — tabs, project explorer, syntax-aware highlighting, selection, clipboard, undo/redo, completion list, signature help, go to definition (F12 or Ctrl+click)
- **Find / replace** — live match highlighting, case toggle, replace next / all
- **Build & run** — compile and launch from the toolbar; console output in the bottom panel
- **Debugger** — Linux x64 and aarch64, and macOS arm64: breakpoints, step controls, call stack, watches, DWARF locals, and hover values. Windows: the same source-level session on x64. macOS x64: launch, stop, and DWARF source lines.
- **Native UI** — menus, tabs, scrollbars, and window chrome without a browser or Electron shell

## Requirements

| Dependency | Notes |
|------------|--------|
| [Arctyx](https://github.com/Karutoh/Arctyx) toolchain | `ArctyxTools` from a local build or an [Arctyx release](https://github.com/Karutoh/Arctyx/releases) package. |
| ASL | Shared library for `Console`, `Str`, and `Vector`. Local builds use `ArctyxProjects/ASL`. |
| Linux | Wayland compositor, `libwayland-client`, XKB |
| Windows | Win32 (`user32`, `gdi32`, `comdlg32`). Cross-build from Linux with `--target windows` |
| macOS | Cocoa through AppKit, Foundation, Core Graphics, and the Objective-C runtime |

## Releases

[GitHub Releases](https://github.com/Karutoh/ArctyxStudio/releases) contain prebuilt packages:

- `arctyx-studio-linux-x64.tar.gz`
- `arctyx-studio-linux-aarch64.tar.gz`
- `arctyx-studio-windows-x64.zip`
- `arctyx-studio-macos-arm64.tar.gz`
- `arctyx-studio-macos-x64.tar.gz`

Each archive includes the Studio binary, the ASL shared library, assets, and examples. Launch with `./arctyx-studio` on Linux and macOS, or `arctyx-studio.cmd` on Windows. Install Arctyx separately, then point Studio at that toolchain on first launch. Linux still needs a Wayland compositor plus `libwayland-client`, `libwayland-cursor`, and `libxkbcommon`.

A tag named `v*`, `alpha-v*`, or `beta-v*` publishes the packages. Pushes and pull requests to `main` build and test the same packages. Each CI job builds [Arctyx](https://github.com/Karutoh/Arctyx) from source, builds [ASL](https://github.com/Karutoh/ASL) with that toolchain, and compiles Studio against the ASL shared library. Arctyx stays out of the Studio package.

Local layout:

```text
CLionProjects/
  Arctyx/                 # language + ArctyxTools
ArctyxProjects/
  ASL/                    # Console, Str, Vector
  ArctyxStudio/           # this repository
```

Local builds use `ArctyxTools` with `ArctyxStudio.arctyx`. Pass `--heap` when the heap unit is not next to `ArctyxTools`.

## Build

`ArctyxStudio.arctyx` sets `entry=src/Main.actx`, `output=ArctyxStudio`, `arch=x64`, `target=windows`, `mode=debug`, and `gui=1`. Command-line flags override the matching project values.

`library=` names a shared library without its extension, such as `library=../ASL/ASL`. Studio and `ArctyxTools` add `.so`, `.dll`, or `.dylib` for the selected target. A static library keeps `.arclib`.

Host build:

```bash
ArctyxTools --heap /path/to/Heap ArctyxStudio.arctyx
```

On Windows this writes `ArctyxStudio.exe`. On Linux and macOS, override the project target:

```bash
ArctyxTools --arch x64 --target linux --heap /path/to/Heap -o ArctyxStudio ArctyxStudio.arctyx
ArctyxTools --arch aarch64 --target macos --heap /path/to/Heap -o ArctyxStudio ArctyxStudio.arctyx
```

Cross-compile from Linux:

```bash
ArctyxTools --gui --arch x64 --target windows --heap /path/to/Heap -o ArctyxStudio.exe ArctyxStudio.arctyx
ArctyxTools --arch x64 --target macos --heap /path/to/Heap -o ArctyxStudio-macos ArctyxStudio.arctyx
```

Release packages compile with `--release` and the architecture, target, heap, output, kind, and Windows GUI or console flags for that platform.

## Usage

1. Launch Studio on the host OS. On first launch, enter the Arctyx folder or `ArctyxTools` path, or leave the prompt empty to browse. Studio settings, including that toolchain path and the last project, are saved in `arctyxstudio` in the Studio root directory. Use **File → Set Arctyx Path…** to change it later.
2. **File → Open Project…** to load an `.arctyx` project, or open individual sources.
3. Edit in the main pane; use **Edit → Find** (Ctrl+F) for search.
4. **Build** / **Run** from the menu or toolbar; use the bottom console for output.
5. On Linux, and on macOS arm64, debug with gutter breakpoints and the debugger panel. Hover a local while the debuggee is stopped to see its value.

Sample source lives in [`examples/hello.actx`](examples/hello.actx).

## Layout

```text
src/Main.actx              Entry
src/*.actx                 Portable editor, project, and UI
src/*_Linux.actx           Wayland window, build, debugger
src/*_Windows.actx         Win32 window, build, debugger
src/*_MacOS.actx           Cocoa window, build, debugger
src/Debug_*.actx           Debugger OS helpers for Linux, Windows, and macOS
src/Dwarf.actx             DWARF 4 reader for ELF, PE, and Mach-O
src/Cocoa_MacOS.actx       Cocoa window, dialogs, and framebuffer present
assets/                   Bitmap fonts
examples/                 Sample Arctyx sources
ArctyxStudio.arctyx       Studio’s own project manifest
```

## License

Licensed under the **Apache License 2.0** — see [LICENSE](LICENSE).

You may use Arctyx Studio **for free**, including to develop commercial software. Redistribution and forks should keep the copyright and license notices required by Apache 2.0.

## Credits

- **Arctyx Studio** — Karutoh / Arron
- Built on the **Arctyx** language and toolchain
