# Arctyx Studio

A **pure-Arctyx** IDE for editing, building, running, and debugging [Arctyx](https://github.com/Karutoh/Arctyx) programs on Linux, Windows, and macOS.

Almost the entire application is written in Arctyx. Platform windowing uses the native API for each OS. DWARF source mapping is read in Arctyx. macOS windowing and dialogs call Cocoa from Arctyx.

## Features

- **Editor** — tabs, project explorer, syntax-aware highlighting, selection, clipboard, undo/redo
- **Find / replace** — live match highlighting, case toggle, replace next / all
- **Build & run** — compile and launch from the toolbar; console output in the bottom panel
- **Debugger** — Linux: breakpoints, step controls, call stack, watches, DWARF source mapping. Windows and macOS: launch and stop the debuggee (source-line debugging needs DWARF in those binaries)
- **Native UI** — menus, tabs, scrollbars, and window chrome without a browser or Electron shell

## Requirements

| Dependency | Notes |
|------------|--------|
| [Arctyx](https://github.com/Karutoh/Arctyx) toolchain | `ArctyxTools` built (default `../Arctyx/build/ArctyxTools`). Release packages already bundle a matching toolchain. |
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

Each archive includes the Studio binary, assets, examples, and a matching Arctyx toolchain under `toolchain/`. Launch with `./arctyx-studio` on Linux and macOS, or `arctyx-studio.cmd` on Windows. Linux still needs a Wayland compositor plus `libwayland-client`, `libwayland-cursor`, and `libxkbcommon`.

A tag named `v*` publishes the packages. Pushes and pull requests to `main` build and test the same packages. Each CI job downloads the matching archive from the latest [Arctyx release](https://github.com/Karutoh/Arctyx/releases) and compiles Studio with that toolchain.

Local layout:

```text
CLionProjects/
  Arctyx/                 # language + ArctyxTools
ArctyxProjects/
  ArctyxStudio/           # this repository
```

Makefile uses `../../CLionProjects/Arctyx` when that folder exists, otherwise the sibling `../Arctyx` tree. Override with `ARCTYX_ROOT` / `ARCTYX_TOOLS` if your trees differ.

## Build

```bash
make
```

On Linux this writes `ArctyxStudio`. On macOS it writes `ArctyxStudio`. On Windows it writes `ArctyxStudio.exe`.

The same Studio binary can be built from the project file:

```bash
ArctyxTools --heap /path/to/Heap ArctyxStudio.arctyx
```

`ArctyxStudio.arctyx` sets `entry=src/Main.arc`, `output=ArctyxStudio`, `mode=debug`, and `gui=1`. Command-line `--arch` and `--target` override the project when cross-compiling.

Cross-compile from Linux:

```bash
make studio-windows
make studio-macos
```

`studio-macos` writes the Mach-O executable.

```bash
make run          # build (if needed) and launch
make clean
```

## Usage

1. Launch Studio on the host OS. On first launch, enter the Arctyx folder or `ArctyxTools` path, or leave the prompt empty to browse. Studio settings, including that toolchain path and the last project, are saved in `arctyxstudio` in the Studio root directory. Release packages that already set `ARCTYX_TOOLS` skip the prompt. Use **File → Set Arctyx Path…** to change it later.
2. **File → Open Project…** to load an `.arctyx` project, or open individual sources.
3. Edit in the main pane; use **Edit → Find** (Ctrl+F) for search.
4. **Build** / **Run** from the menu or toolbar; use the bottom console for output.
5. On Linux, debug with gutter breakpoints and the debugger panel.

Sample source lives in [`examples/hello.arc`](examples/hello.arc).

## Layout

```text
src/Main.arc              Entry
src/*.arc                 Portable editor, project, and UI
src/*_Linux.arc           Wayland window, build, debugger
src/*_Windows.arc         Win32 window, build, debugger
src/*_MacOS.arc           Cocoa window, build, debugger
src/Debug_*.arc           Debugger OS helpers for Linux, Windows, and macOS
src/Dwarf.arc             DWARF 4 reader for ELF, PE, and Mach-O
src/Cocoa_MacOS.arc       Cocoa window, dialogs, and framebuffer present
assets/                   Bitmap fonts
examples/                 Sample Arctyx sources
Makefile                  Build & run
ArctyxStudio.arctyx       Studio’s own project manifest
```

## License

Licensed under the **Apache License 2.0** — see [LICENSE](LICENSE).

You may use Arctyx Studio **for free**, including to develop commercial software. Redistribution and forks should keep the copyright and license notices required by Apache 2.0.

## Credits

- **Arctyx Studio** — Karutoh / Arron
- Built on the **Arctyx** language and toolchain
