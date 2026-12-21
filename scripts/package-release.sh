#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 4 ]]; then
	echo "Usage: $0 <studio-dir> <arctyx-build-dir> <stage-dir> <arctyx-source-dir>" >&2
	exit 1
fi

studio_dir=$(cd "$1" && pwd)
arctyx_build=$(cd "$2" && pwd)
stage_dir=$3
arctyx_source=$(cd "$4" && pwd)

rm -rf "$stage_dir"
mkdir -p "$stage_dir/lib" "$stage_dir/assets" "$stage_dir/examples" "$stage_dir/toolchain/plugins/architectures" "$stage_dir/toolchain/plugins/languages" "$stage_dir/toolchain/std"

copy_if_exists() {
	local src=$1
	local dest=$2
	if [[ -e $src ]]; then
		cp -a "$src" "$dest"
	fi
}

uname_s=$(uname -s)
windows_host=0
case $uname_s in
	MINGW*|MSYS*|CYGWIN*|UCRT*) windows_host=1 ;;
esac

if [[ $windows_host -eq 1 && -f $studio_dir/ArctyxStudio.exe ]]; then
	copy_if_exists "$studio_dir/ArctyxStudio.exe" "$stage_dir/"
elif [[ -f $studio_dir/ArctyxStudio ]]; then
	copy_if_exists "$studio_dir/ArctyxStudio" "$stage_dir/"
elif [[ -f $studio_dir/ArctyxStudio.exe ]]; then
	copy_if_exists "$studio_dir/ArctyxStudio.exe" "$stage_dir/"
else
	echo "ArctyxStudio was not found in $studio_dir" >&2
	exit 1
fi

copy_if_exists "$studio_dir/assets/." "$stage_dir/assets/"
copy_if_exists "$studio_dir/examples/." "$stage_dir/examples/"
copy_if_exists "$studio_dir/README.md" "$stage_dir/"
copy_if_exists "$studio_dir/LICENSE" "$stage_dir/"

if [[ -f $arctyx_build/ArctyxTools.exe ]]; then
	copy_if_exists "$arctyx_build/ArctyxTools.exe" "$stage_dir/toolchain/"
	copy_if_exists "$arctyx_build/libArctyx.dll" "$stage_dir/toolchain/"
	copy_if_exists "$arctyx_build/Arctyx.dll" "$stage_dir/toolchain/"
	copy_if_exists "$arctyx_build/vcruntime140.dll" "$stage_dir/toolchain/"
	copy_if_exists "$arctyx_build/vcruntime140_1.dll" "$stage_dir/toolchain/"
	copy_if_exists "$arctyx_build/msvcp140.dll" "$stage_dir/toolchain/"
elif [[ -f $arctyx_build/ArctyxTools ]]; then
	copy_if_exists "$arctyx_build/ArctyxTools" "$stage_dir/toolchain/"
	copy_if_exists "$arctyx_build/libArctyx.so" "$stage_dir/toolchain/"
	copy_if_exists "$arctyx_build/libArctyx.dylib" "$stage_dir/toolchain/"
else
	echo "ArctyxTools was not found in $arctyx_build" >&2
	exit 1
fi

shopt -s nullglob
for plugin in "$arctyx_build"/plugins/architectures/* "$arctyx_build"/plugins/languages/*; do
	case $plugin in
		*.dll|*.so|*.dylib)
			dest_dir=$stage_dir/toolchain/plugins/$(basename "$(dirname "$plugin")")
			cp -a "$plugin" "$dest_dir/"
			;;
	esac
done
shopt -u nullglob

cp -a "$arctyx_source/std/." "$stage_dir/toolchain/std/"
shopt -s nullglob
for heap in "$arctyx_source"/Heap*.arc; do
	cp -a "$heap" "$stage_dir/toolchain/"
done
shopt -u nullglob

find_windows_cxx() {
	local candidate machine
	for candidate in "${CXX:-}" g++ x86_64-w64-mingw32-g++ clang++; do
		if [[ -z $candidate ]] || ! command -v "$candidate" >/dev/null 2>&1; then
			continue
		fi
		machine=$("$candidate" -dumpmachine 2>/dev/null || true)
		if [[ $machine == *mingw* || $machine == *windows* ]]; then
			echo "$candidate"
			return 0
		fi
	done
	return 1
}

find_runtime_dll() {
	local cxx=$1
	local dll=$2
	local printed bindir dir
	printed=$("$cxx" -print-file-name="$dll")
	if [[ -f $printed ]]; then
		echo "$printed"
		return 0
	fi

	bindir=$(dirname "$(command -v "$cxx")")
	for dir in \
		"$bindir" \
		"$bindir/../lib" \
		"$bindir/../x86_64-w64-mingw32/bin" \
		"$bindir/../../x86_64-w64-mingw32/bin" \
		"$bindir/../lib/gcc/x86_64-w64-mingw32"/*; do
		if [[ -f $dir/$dll ]]; then
			echo "$dir/$dll"
			return 0
		fi
	done
	return 1
}

if [[ -f $stage_dir/toolchain/ArctyxTools.exe ]]; then
	copied=0
	if [[ -f $stage_dir/toolchain/libArctyx.dll ]]; then
		for dll in libstdc++-6.dll libgcc_s_seh-1.dll libwinpthread-1.dll libssp-0.dll libc++.dll libunwind.dll libatomic-1.dll; do
			if [[ -f $arctyx_build/$dll ]]; then
				cp -a "$arctyx_build/$dll" "$stage_dir/toolchain/"
				copied=1
			fi
		done
		if [[ $copied -eq 0 ]]; then
			cxx=$(find_windows_cxx) || {
				echo "Could not find a MinGW C++ compiler to locate runtime DLLs." >&2
				exit 1
			}
			for dll in libstdc++-6.dll libgcc_s_seh-1.dll libwinpthread-1.dll libssp-0.dll libc++.dll libunwind.dll libatomic-1.dll; do
				if dll_path=$(find_runtime_dll "$cxx" "$dll"); then
					cp -a "$dll_path" "$stage_dir/toolchain/"
					copied=1
				fi
			done
			if [[ $copied -eq 0 ]]; then
				echo "MinGW runtime DLLs were not found for $cxx." >&2
				exit 1
			fi
		fi
	elif [[ -f $stage_dir/toolchain/Arctyx.dll ]]; then
		for dll in vcruntime140.dll vcruntime140_1.dll msvcp140.dll; do
			if [[ -f $stage_dir/toolchain/$dll ]]; then
				copied=1
			elif [[ -f $arctyx_build/$dll ]]; then
				cp -a "$arctyx_build/$dll" "$stage_dir/toolchain/"
				copied=1
			elif [[ -f /c/Windows/System32/$dll ]]; then
				cp -a "/c/Windows/System32/$dll" "$stage_dir/toolchain/"
				copied=1
			elif [[ -f /mnt/c/Windows/System32/$dll ]]; then
				cp -a "/mnt/c/Windows/System32/$dll" "$stage_dir/toolchain/"
				copied=1
			elif command -v cygpath >/dev/null 2>&1 && [[ -f $(cygpath -u "$SYSTEMROOT")/System32/$dll ]]; then
				cp -a "$(cygpath -u "$SYSTEMROOT")/System32/$dll" "$stage_dir/toolchain/"
				copied=1
			fi
		done
		if [[ $copied -eq 0 ]]; then
			echo "MSVC runtime DLLs were not found." >&2
			exit 1
		fi
	else
		echo "Arctyx.dll was not found in $arctyx_build" >&2
		exit 1
	fi

	cat > "$stage_dir/arctyx-studio.cmd" <<'EOF'
@echo off
set "ROOT=%~dp0"
set "ARCTYX_TOOLS=%ROOT%toolchain\ArctyxTools.exe"
set "ARCTYX_HEAP=%ROOT%toolchain\std\Heap"
if exist "%ROOT%toolchain\Heap_Windows.arc" set "ARCTYX_HEAP=%ROOT%toolchain\Heap"
if exist "%ROOT%toolchain\Heap.arc" set "ARCTYX_HEAP=%ROOT%toolchain\Heap"
set "PATH=%ROOT%toolchain;%PATH%"
start "" "%ROOT%ArctyxStudio.exe"
EOF
else
	cat > "$stage_dir/arctyx-studio" <<'EOF'
#!/usr/bin/env bash
set -euo pipefail
root=$(cd "$(dirname "$0")" && pwd)
export ARCTYX_TOOLS="$root/toolchain/ArctyxTools"
export ARCTYX_HEAP="$root/toolchain/std/Heap"
if ls "$root/toolchain"/Heap*.arc >/dev/null 2>&1; then
	export ARCTYX_HEAP="$root/toolchain/Heap"
fi
exec "$root/ArctyxStudio" "$@"
EOF
	chmod +x "$stage_dir/arctyx-studio" "$stage_dir/ArctyxStudio"
fi

echo "Staged release files in $stage_dir"
