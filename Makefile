# Arctyx Studio — pure-Arctyx IDE for Linux, Windows, and macOS.
# Linux debugger helper: libarctyx_dwarf.so
# macOS window helper: libarctyx_mac.dylib (built on Darwin)
ARCTYX_ROOT ?= $(abspath ../Arctyx)
HEAP ?= $(ARCTYX_ROOT)/std/Heap
SRC := $(abspath src/Main.arc)
OUT := $(abspath ArctyxStudio)

LIBDIR := $(abspath lib)
DWARF_SRC := native/linux/dwarf_line.c
DWARF_SO := $(LIBDIR)/libarctyx_dwarf.so
MAC_SRC := native/macos/studio_mac.m
MAC_DYLIB := $(LIBDIR)/libarctyx_mac.dylib

UNAME := $(shell uname -s)
ifeq ($(OS),Windows_NT)
WINDOWS_HOST := 1
else
WINDOWS_HOST := $(filter MINGW% MSYS% CYGWIN% UCRT%,$(UNAME))
endif

ifeq ($(WINDOWS_HOST),)
ARCTYX_TOOLS ?= $(ARCTYX_ROOT)/build/ArctyxTools
else
ARCTYX_TOOLS ?= $(ARCTYX_ROOT)/build/ArctyxTools.exe
endif
TOOLS_DIR := $(dir $(ARCTYX_TOOLS))
TOOLS_BIN := $(notdir $(ARCTYX_TOOLS))

.PHONY: all studio studio-windows studio-macos clean run dwarf mac-helper

all: studio

$(DWARF_SO): $(DWARF_SRC)
	@mkdir -p $(LIBDIR)
	gcc -shared -fPIC -O2 -o $(DWARF_SO) $(DWARF_SRC)

dwarf: $(DWARF_SO)

$(MAC_DYLIB): $(MAC_SRC)
	@mkdir -p $(LIBDIR)
	clang -dynamiclib -fobjc-arc -O2 -framework Cocoa -install_name @rpath/libarctyx_mac.dylib -o $(MAC_DYLIB) $(MAC_SRC)

mac-helper: $(MAC_DYLIB)

studio: $(SRC)
ifeq ($(UNAME),Darwin)
studio: $(MAC_DYLIB)
	cd $(TOOLS_DIR) && ./$(TOOLS_BIN) --target macos --heap $(HEAP) $(SRC) $(OUT).new > /tmp/arctyx_studio_build.log 2>&1 || { cat /tmp/arctyx_studio_build.log; exit 1; }
	chmod +x $(OUT).new
	mv -f $(OUT).new $(OUT)
else ifeq ($(UNAME),Linux)
studio: $(DWARF_SO)
	# Write to .new then replace — ETXTBSY if the IDE is still running on $(OUT).
	cd $(TOOLS_DIR) && ./$(TOOLS_BIN) -g --target linux --heap $(HEAP) $(SRC) $(OUT).new > /tmp/arctyx_studio_build.log 2>&1 || { cat /tmp/arctyx_studio_build.log; exit 1; }
	chmod +x $(OUT).new
	mv -f $(OUT).new $(OUT)
else
studio:
	cd $(TOOLS_DIR) && ./$(TOOLS_BIN) --target windows --heap $(HEAP) $(SRC) $(OUT).exe > /tmp/arctyx_studio_build.log 2>&1 || { cat /tmp/arctyx_studio_build.log; exit 1; }
endif

studio-windows: $(SRC)
	cd $(TOOLS_DIR) && ./$(TOOLS_BIN) --target windows --arch x64 --heap $(HEAP) $(SRC) $(abspath ArctyxStudio.exe) > /tmp/arctyx_studio_win_build.log 2>&1

studio-macos: $(SRC)
	cd $(TOOLS_DIR) && ./$(TOOLS_BIN) --target macos --arch x64 --heap $(HEAP) $(SRC) $(abspath ArctyxStudio-macos) > /tmp/arctyx_studio_mac_build.log 2>&1

run: studio
ifeq ($(UNAME),Darwin)
	cd $(CURDIR) && DYLD_LIBRARY_PATH="$(LIBDIR)$${DYLD_LIBRARY_PATH:+:$$DYLD_LIBRARY_PATH}" $(OUT)
else ifeq ($(UNAME),Linux)
	cd $(CURDIR) && WAYLAND_DISPLAY="$${WAYLAND_DISPLAY:-wayland-1}" $(OUT)
else
	cd $(CURDIR) && $(OUT).exe
endif

clean:
	rm -f $(OUT) $(OUT).new $(OUT).exe ArctyxStudio-macos "Arctyx Studio" "Arctyx Studio.new" Studio Studio.new $(DWARF_SO) $(MAC_DYLIB)
