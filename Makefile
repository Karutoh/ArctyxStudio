# Arctyx Studio — pure-Arctyx Wayland IDE
# Only native piece: libarctyx_dwarf.so (DWARF line tables for the debugger).
ARCTYX_ROOT ?= $(abspath ../Arctyx)
ARCTYX_TOOLS ?= $(ARCTYX_ROOT)/cmake-build-debug/ArctyxTools
HEAP ?= $(ARCTYX_ROOT)/std/linux/Heap.arc
SRC := $(abspath src/Main.arc)
OUT := $(abspath ArctyxStudio)

LIBDIR := $(abspath lib)
DWARF_SRC := native/linux/dwarf_line.c
DWARF_SO := $(LIBDIR)/libarctyx_dwarf.so

.PHONY: all studio clean run dwarf

all: studio

$(DWARF_SO): $(DWARF_SRC)
	@mkdir -p $(LIBDIR)
	gcc -shared -fPIC -O2 -o $(DWARF_SO) $(DWARF_SRC)

dwarf: $(DWARF_SO)

studio: $(DWARF_SO) $(SRC) src/linux/Window.arc src/linux/Draw.arc src/linux/Ui.arc \
		src/linux/FontData.arc src/linux/Libc.arc src/linux/Wayland.arc src/linux/XdgShell.arc \
		src/linux/Buffer.arc src/linux/Editor.arc src/linux/Xkb.arc src/linux/Build.arc \
		src/linux/OutLog.arc src/linux/BuildLog.arc src/linux/FindBar.arc src/linux/WatchBar.arc \
		src/linux/Clipboard.arc src/linux/Decoration.arc \
		src/linux/Project.arc src/linux/Dialog.arc src/linux/Breakpoints.arc \
		src/linux/Debugger.arc src/linux/Dwarf.arc
	# Write to .new then replace — ETXTBSY if the IDE is still running on $(OUT).
	cd $(dir $(ARCTYX_TOOLS)) && ./ArctyxTools -g --target linux --heap $(HEAP) $(SRC) $(OUT).new > /tmp/arctyx_studio_build.log 2>&1
	chmod +x $(OUT).new
	mv -f $(OUT).new $(OUT)

run: studio
	cd $(CURDIR) && WAYLAND_DISPLAY="$${WAYLAND_DISPLAY:-wayland-1}" $(OUT)

clean:
	rm -f $(OUT) $(OUT).new "Arctyx Studio" "Arctyx Studio.new" Studio Studio.new $(DWARF_SO)
