# Arctyx Studio — pure-Arctyx IDE for Linux, Windows, and macOS.
ifeq ($(origin ARCTYX_ROOT),undefined)
ifneq ($(wildcard ../../CLionProjects/Arctyx),)
ARCTYX_ROOT := $(abspath ../../CLionProjects/Arctyx)
else
ARCTYX_ROOT := $(abspath ../Arctyx)
endif
endif
ifneq ($(wildcard $(ARCTYX_ROOT)/Heap*.arc),)
HEAP ?= $(ARCTYX_ROOT)/Heap
else
HEAP ?= $(ARCTYX_ROOT)/std/Heap
endif
SRC := $(abspath src/Main.arc)
PROJ := $(abspath ArctyxStudio.arctyx)
OUT := $(abspath ArctyxStudio)

UNAME := $(shell uname -s)
UNAME_M := $(shell uname -m)
ifeq ($(UNAME_M),aarch64)
ARCH := aarch64
else ifeq ($(UNAME_M),arm64)
ARCH := aarch64
else
ARCH := x64
endif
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

.PHONY: all studio studio-windows studio-macos clean run

all: studio

studio: $(SRC) $(PROJ)
ifeq ($(UNAME),Darwin)
studio:
	cd $(TOOLS_DIR) && ./$(TOOLS_BIN) --target macos --arch $(ARCH) --heap $(HEAP) $(PROJ) $(OUT).new > /tmp/arctyx_studio_build.log 2>&1 || { cat /tmp/arctyx_studio_build.log; exit 1; }
	chmod +x $(OUT).new
	mv -f $(OUT).new $(OUT)
else ifeq ($(UNAME),Linux)
studio:
	# Write to .new then replace — ETXTBSY if the IDE is still running on $(OUT).
	cd $(TOOLS_DIR) && ./$(TOOLS_BIN) -g --target linux --arch $(ARCH) --heap $(HEAP) $(PROJ) $(OUT).new > /tmp/arctyx_studio_build.log 2>&1 || { cat /tmp/arctyx_studio_build.log; exit 1; }
	chmod +x $(OUT).new
	mv -f $(OUT).new $(OUT)
else
studio:
	cd $(TOOLS_DIR) && ./$(TOOLS_BIN) --target windows --arch $(ARCH) --heap $(HEAP) $(PROJ) > /tmp/arctyx_studio_build.log 2>&1 || { cat /tmp/arctyx_studio_build.log; exit 1; }
endif

studio-windows: $(SRC) $(PROJ)
	cd $(TOOLS_DIR) && ./$(TOOLS_BIN) --gui --target windows --arch x64 --heap $(HEAP) $(PROJ) $(abspath ArctyxStudio.exe) > /tmp/arctyx_studio_win_build.log 2>&1

studio-macos: $(SRC) $(PROJ)
	cd $(TOOLS_DIR) && ./$(TOOLS_BIN) --target macos --arch x64 --heap $(HEAP) $(PROJ) $(abspath ArctyxStudio-macos) > /tmp/arctyx_studio_mac_build.log 2>&1

run: studio
ifeq ($(UNAME),Darwin)
	cd $(CURDIR) && $(OUT)
else ifeq ($(UNAME),Linux)
	cd $(CURDIR) && WAYLAND_DISPLAY="$${WAYLAND_DISPLAY:-wayland-1}" $(OUT)
else
	cd $(CURDIR) && $(OUT).exe
endif

clean:
	rm -f $(OUT) $(OUT).new $(OUT).exe ArctyxStudio-macos "Arctyx Studio" "Arctyx Studio.new" Studio Studio.new
