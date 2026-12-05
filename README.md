# ydt1 vendor blobs

Proprietary vendor files for the ydt1 Android study tablet (MediaTek MT6761 /
MT6762). The snapshot was extracted from a Xiaomi Archimedes MT6761 firmware of
the same platform and adapted for this device.

This repository is organized like a LineageOS vendor repository: it is the
source of truth for the files extracted from the firmware and for the makefiles
that expose them to an Android build.

## Scope

- Device path: `vendor/ydt1/ydt1`
- Platform: MediaTek MT6761
- Consumer: the `device/ydt1/ydt1` device tree on `lineage-18.1`
- Main use: 64-bit user space with the MTK vendor stack
- IMS work: preserve the stock MTK RIL/IMS/modem interface and record
  carrier-specific behaviour separately

## Layout

```text
Android.mk                    vendor overlays as prebuilts into /vendor/overlay
BoardConfigVendor.mk          board-specific vendor flags
ydt1-vendor.mk                PRODUCT_COPY_FILES for the blobs, inherited from
                              device/ydt1/ydt1/device.mk
proprietary-files.txt         reviewed extraction manifest
proprietary/                  extracted files, preserving vendor paths
metadata/                     source, build, hash, and partition records
scripts/extract-files.sh      reproducible extraction entry point
scripts/setup-makefiles.sh    makefile generation entry point
tools/                        host-side helpers
```

`ydt1-vendor.mk` must not be included from `Android.mk`: that file is evaluated
after product configuration is final, when `PRODUCT_COPY_FILES` is readonly.

## Extraction rules

Only files from `system`, `system_ext`, `product`, `vendor`, `odm`, and the
firmware package may be considered. Do not copy these into the repository:

- `nvram`, `nvdata`, `protect`, `persist`, or any IMEI/calibration data
- live modem runtime state or user data
- full partition images unless a release specifically requires one
- private keys, device certificates, or account data

Every imported file must have a source record and SHA-256 in `metadata/`. The
source record must identify the firmware build, partition, path, extraction
date, and whether the file is 32-bit or 64-bit.

Files under `proprietary/` are kept byte-for-byte as shipped, including their
original line endings. Do not reformat them: several MTK configuration parsers
are sensitive to the exact bytes, and the repository history is built around
that guarantee.

## Basic use

From a Lineage/AOSP tree:

```sh
./vendor/ydt1/ydt1/scripts/setup-makefiles.sh
```

For a device connected with elevated ADB:

```sh
./vendor/ydt1/ydt1/scripts/extract-files.sh --adb
```

The extractor reads `proprietary-files.txt`, writes into `proprietary/`, and
updates the metadata manifest. It never reads NVRAM or calibration partitions.

## Current status

The snapshot covers the MTK RIL/IMS, Wi-Fi/Bluetooth, camera, audio, display,
sensor, firmware, and kernel-module files. The source firmware is tagged in
`metadata/source-device.txt` and every file has a SHA-256 row in
`metadata/extracted-files.tsv`.

`ydt1-vendor.mk` is generated from `proprietary-files.txt` and then curated by
hand. Compared to a straight generation it drops 120 entries, including:

- the two donor engineering apps (EmCamera, MTKThermalManager), which are not
  shipped;
- HAL services the device tree provides from source, or where the vendor's
  32-bit prebuilt is used instead of the 64-bit one;
- files that collide with soong install rules for the same `/vendor` path.

Treat the committed `ydt1-vendor.mk` as authoritative and review the diff before
accepting any regeneration.

### Known issue

`tools/setup_makefiles.py` still writes its output to `archimedes-vendor.mk`,
the filename from the donor device, and it emits the uncurated 835-entry list.
Running `scripts/setup-makefiles.sh` therefore creates a stale extra file rather
than refreshing `ydt1-vendor.mk`. It is left as-is until the curation rules can
be expressed in the generator instead of being applied by hand.

## License

The makefiles and scripts are Apache-2.0 unless stated otherwise. Extracted
vendor binaries remain under their original copyright and license terms; this
repository does not relicense them.
