# Custom kernel `6.8.12-<ABI>-tegra-hades`

hades (AGX Orin dev kit) runs the same custom kernel as the elia recipe in
[README_custom_kernel_elia.md](README_custom_kernel_elia.md): stock NVIDIA config
plus `NF_CONNTRACK_MARK=y`, `NETFILTER_XT_CONNMARK=m` (Tailscale's connmark
workaround) and `LOGITECH_FF=y`. Follow that recipe, with these differences.

First built 2026-10-13 (1021, L4T 39.2.0).

## Differences from the elia recipe
- Suffix `-<ABI>-tegra-hades`; boot image `/boot/Image.hades-<ABI>`
  (the 1021 build is `/boot/Image.hades`).
- Build **before** upgrading the L4T packages, so the custom kernel is ready
  when the upgrade resets extlinux (`nv-update-extlinux` sets `DEFAULT primary`):
  ```bash
  sudo scripts/get_kernel_sources.sh --force-backup --l4t-version 39.2.2
  head -1 /usr/src/kernel/kernel-noble/debian.nvidia-tegra/changelog   # 6.8.0-<ABI>.x
  ```
  `.config` comes from the running hades kernel; set `LOCALVERSION` to the new
  ABI (recipe step 1) before building.
- Check the OOT display driver matches the new userspace before rebooting:
  `modinfo -F version /lib/modules/6.8.12-<ABI>-tegra-hades/updates/opensrc-disp/nvidia.ko`
  (39.2.2: 595.113).
- extlinux: keep the previous custom kernel as `LABEL hades-<oldABI>`
  ("network-only fallback": connmark works, GPU modules mismatch the new
  userspace) and trial-boot against it rather than `primary` (no connmark):
  ```bash
  sudo extlinux-boot try hades --fallback hades-1021
  ```
- No DKMS modules on hades.
