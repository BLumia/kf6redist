#!/usr/bin/env bash
# Build all KF6 6.33 + Breeze recipes in dependency order into a local channel.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CHANNEL="${KF6_CONDA_CHANNEL:-$ROOT/channel}"
CONDA_BUILD="${CONDA_BUILD:-conda-build}"
CONDA_BIN="${CONDA_BIN:-$(command -v conda || true)}"
CONDA_FORGE="${CONDA_FORGE:-https://mirrors.tuna.tsinghua.edu.cn/anaconda/cloud/conda-forge}"
export CONDA_PKGS_DIRS="${CONDA_PKGS_DIRS:-$ROOT/.pkgs}"
export CONDA_BUILD_CACHE_PATH="${CONDA_BUILD_CACHE_PATH:-$ROOT/.conda-build-cache}"
mkdir -p "$CHANNEL" "$CONDA_BUILD_CACHE_PATH"

cd "$ROOT"
mapfile -t PKGS < "$ROOT/build-order.txt"
for i in "${!PKGS[@]}"; do
    pkg="${PKGS[$i]}"
    args=("$ROOT/recipes/$pkg" --output-folder "$CHANNEL" --override-channels \
          -c "file://$CHANNEL" -c "$CONDA_FORGE" --no-include-recipe --no-anaconda-upload --skip-existing)
    if [ "$i" -eq 0 ]; then
        args=("$ROOT/recipes/$pkg" --output-folder "$CHANNEL" --override-channels \
              -c "$CONDA_FORGE" --no-include-recipe --no-anaconda-upload --skip-existing)
    fi
    echo "===== building $pkg ====="
    "$CONDA_BUILD" "${args[@]}"
    "$CONDA_BIN" index "$CHANNEL" >/dev/null 2>&1 || true
    if [ "${KF6_CONDA_PURGE:-0}" = "1" ]; then
        # Reclaim build/test environments and tarballs on small CI disks.
        "$CONDA_BUILD" purge >/dev/null 2>&1 || true
        "$CONDA_BIN" clean --tarballs -y >/dev/null 2>&1 || true
    fi
done
