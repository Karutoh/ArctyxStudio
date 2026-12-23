#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 2 ]]; then
	echo "Usage: $0 <studio-dir> <stage-dir>" >&2
	exit 1
fi

studio_dir=$(cd "$1" && pwd)
stage_dir=$2

rm -rf "$stage_dir"
mkdir -p "$stage_dir/lib" "$stage_dir/assets" "$stage_dir/examples"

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
copy_if_exists "$studio_dir/ASL.dll" "$stage_dir/"
copy_if_exists "$studio_dir/ASL.so" "$stage_dir/"
copy_if_exists "$studio_dir/ASL.dylib" "$stage_dir/"
if [[ -d $studio_dir/ASL ]]; then
	mkdir -p "$stage_dir/ASL"
	copy_if_exists "$studio_dir/ASL/." "$stage_dir/ASL/"
fi

if [[ -f $stage_dir/ArctyxStudio.exe ]]; then
	cat > "$stage_dir/arctyx-studio.cmd" <<'EOF'
@echo off
set "ROOT=%~dp0"
start "" "%ROOT%ArctyxStudio.exe"
EOF
else
	cat > "$stage_dir/arctyx-studio" <<'EOF'
#!/usr/bin/env bash
set -euo pipefail
root=$(cd "$(dirname "$0")" && pwd)
exec "$root/ArctyxStudio" "$@"
EOF
	chmod +x "$stage_dir/arctyx-studio" "$stage_dir/ArctyxStudio"
fi

echo "Staged release files in $stage_dir"
