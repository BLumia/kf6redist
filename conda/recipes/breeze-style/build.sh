#!/usr/bin/env bash
set -euo pipefail
CC="${CC:-$PREFIX/bin/${HOST:-x86_64-conda-linux-gnu}-gcc}"
CXX="${CXX:-$PREFIX/bin/${HOST:-x86_64-conda-linux-gnu}-g++}"
PYTHON="${PYTHON:-$BUILD_PREFIX/bin/python}"
cmake -S "$SRC_DIR" -B build -G Ninja \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_INSTALL_PREFIX="$PREFIX" \
    -DCMAKE_PREFIX_PATH="$PREFIX" \
    -DCMAKE_C_COMPILER="$CC" \
    -DCMAKE_CXX_COMPILER="$CXX" \
    -DCMAKE_C_FLAGS="-I$PREFIX/include" \
    -DCMAKE_CXX_FLAGS="-I$PREFIX/include" \
    -DCMAKE_POSITION_INDEPENDENT_CODE=ON \
    -DCMAKE_INSTALL_RPATH='$ORIGIN' \
    -DBUILD_TESTING=OFF \
    -DBUILD_QT5=OFF -DBUILD_QT6=ON \
    -DWITH_DECORATIONS=OFF -DWITH_WALLPAPERS=OFF \
    -DBUILD_WITH_QTQUICK=OFF -DBUILD_CURSOR=OFF \
    -DPython3_EXECUTABLE="$PYTHON" -DPython_EXECUTABLE="$PYTHON" \
    -DKDE_INSTALL_USE_QT_SYS_PATHS=OFF \
    -DKDE_INSTALL_LIBDIR=lib \
    -DKDE_INSTALL_INCLUDEDIR=include \
    -DKDE_INSTALL_DATADIR=share \
    -DKDE_INSTALL_BINDIR=bin \
    -DKDE_INSTALL_LIBEXECDIR=libexec \
    -DKDE_INSTALL_PLUGINDIR=lib/qt6/plugins
cmake --build build -j "${CPU_COUNT:-$(nproc)}"
cmake --install build
