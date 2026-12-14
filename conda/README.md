# KF6 conda packages

Linux conda packages for the KF6 subset used by BLumia's Qt applications.
Sources are fetched directly from the upstream KDE URLs.

## Layout

```text
recipes/
  kf6-extra-cmake-modules/
  kf6-kcoreaddons/
  ...
  kf6-kxmlgui/
  kf6-kimageformats/
  breeze-style/
conda_build_config.yaml
build-order.txt
build-all.sh
verify-channel.py
```

## Constraints

- KF6 `6.33.0`
- Breeze `6.8.4`
- Qt `6.12.1`
- `c_stdlib_version: 2.28` / `sysroot_linux-64 2.28` or
  `sysroot_linux-aarch64 2.28`, depending on the target platform

Wayland support in `KGuiAddons` / `KWindowSystem` is disabled for now, since
`plasma-wayland-protocols` is not packaged. Qt's own Wayland QPA is still
usable.

## Build

```bash
cd conda
CONDA_BUILD=/path/to/conda-build ./build-all.sh
```

The output channel is `conda/channel/<platform>` (`linux-64` or
`linux-aarch64`). The first package is built against conda-forge; subsequent
packages also see the local channel.

The current channel contains 23 packages per platform: the 22 KF6 6.33 modules
listed in `build-order.txt` plus `breeze-style` 6.8.4.

A consumer can create an environment directly from the channel:

```bash
micromamba create -p /path/to/env \
  -c file://$PWD/conda/channel -c conda-forge \
  qt6-main=6.12.1 kf6-kxmlgui=6.33.0 kf6-kimageformats=6.33.0 \
  breeze-style=6.8.4 gettext
```

The generated channel is local build output and is git-ignored; only the
recipes and scripts are tracked.
