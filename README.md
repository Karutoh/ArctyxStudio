# Arctyx Studio

A **pure-Arctyx** Wayland IDE for editing, building, running, and debugging [Arctyx](https://github.com/Karutoh/Arctyx) programs on Linux.

Almost the entire application is written in Arctyx. The only native helper is a small DWARF line-table library used by the debugger.

![Arctyx Studio](studio_debug_shot.png)

<p align="center"><img src="studio_debugger_shot.png" alt="Debugger" width="720"></p>

## Features

- **Editor** — tabs, project explorer, syntax-aware highlighting, selection, clipboard, undo/redo
- **Find / replace** — live match highlighting, case toggle, replace next / all
- **Build & run** — compile and launch from the toolbar; console output in the bottom panel
- **Debugger** — breakpoints, step controls, call stack, watches, DWARF source mapping
- **Wayland-native UI** — menus, tabs, scrollbars, and window decorations without a browser or Electron shell

## Requirements

| Dependency | Notes |
|------------|--------|
| [Arctyx](https://github.com/Karutoh/Arctyx) toolchain | `ArctyxTools` built (e.g. `cmake-build-debug/ArctyxTools`) |
| Wayland compositor | GNOME, KDE, Sway, etc. |
| `libwayland-client`, XKB | Typical Linux Wayland stack |
| `gcc` | Builds `libarctyx_dwarf.so` |
| Optional: `wl-copy` / `wl-paste` | Clipboard integration |

Sibling layout (default Makefile paths):

```text
CLionProjects/
  Arctyx/           # language + ArctyxTools
  ArctyxStudio/     # this repository
```

Override with `ARCTYX_ROOT` / `ARCTYX_TOOLS` if your trees differ.

## Build

```bash
make -j"$(nproc)"
```

This compiles the DWARF helper, then builds `Studio` with ArctyxTools.

```bash
make run          # build (if needed) and launch
make clean        # remove Studio + libarctyx_dwarf.so
```

## Usage

1. Launch `./Studio` (or `make run`) on a Wayland session.
2. **File → Open Project…** to load an `.arctyx` project, or open individual sources.
3. Edit in the main pane; use **Edit → Find** (Ctrl+F) for search.
4. **Build** / **Run** from the menu or toolbar; use the bottom console for output.
5. Debug with gutter breakpoints and the debugger panel (continue, step, watches).

Sample source lives in [`examples/hello.arc`](examples/hello.arc).

## Layout

```text
src/Main.arc           Entry
src/linux/             Wayland UI, editor, find, build, debugger, …
native/linux/          dwarf_line.c → lib/libarctyx_dwarf.so
assets/                Bitmap fonts
examples/              Sample Arctyx sources
Makefile               Build & run
ArctyxStudio.arctyx    Studio’s own project manifest
```

## License

Licensed under the **Apache License 2.0** — see [LICENSE](LICENSE).

You may use Arctyx Studio **for free**, including to develop commercial software. Redistribution and forks should keep the copyright and license notices required by Apache 2.0.

## Credits

- **Arctyx Studio** — Karutoh / Arron  
- Built on the **Arctyx** language and toolchain  

If you fork this project, please keep attribution to Arctyx Studio and its authors in your README or equivalent credits.
