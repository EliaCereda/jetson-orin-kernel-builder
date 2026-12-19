#!/bin/bash
# Make initramfs-tools initrds fsck the root filesystem before mounting it.
#
# Why it didn't: root is mounted rw by the initrd (`rw` on the cmdline), so
# systemd-fsck-root is always skipped; the initrd would check root itself, but
# its fsck hook resolves root's type via /etc/fstab's `/dev/root`, which doesn't
# exist on Jetson -> "Couldn't identify type of root file system for fsck hook"
# -> fsck/e2fsck left out of the initrd. FSTYPE=ext4 is the hook's explicit
# override. Repair policy stays the Ubuntu default (preen: `fsck -a`, full check
# only when the fs is marked dirty).
#
# Only affects initrds built by update-initramfs (the custom kernels). The stock
# `primary` entry boots NVIDIA's prebuilt /boot/initrd, which has no fsck.
#
# Usage: sudo bash ~/linux/enable-root-fsck.sh
set -euo pipefail
export PATH=/usr/local/sbin:/usr/sbin:/sbin:$PATH

[[ $EUID -eq 0 ]] || { echo "run with sudo"; exit 1; }

CONF=/etc/initramfs-tools/conf.d/fsck-root
EXT=/boot/extlinux/extlinux.conf

cat > "$CONF" <<'EOF'
# Root is ext4; /etc/fstab names it /dev/root, which the fsck hook can't resolve.
# Without this, fsck is not included in the initrd and root is never checked.
FSTYPE=ext4
EOF
echo "wrote $CONF"

# Rebuild every update-initramfs initrd that an extlinux entry boots
fail=0
for initrd in $(awk '$1=="INITRD"{print $2}' "$EXT" | grep '^/boot/initrd.img-' | sort -u); do
  kver="${initrd#/boot/initrd.img-}"
  [[ -d "/lib/modules/$kver" ]] || { echo "skip $kver: no /lib/modules/$kver"; continue; }
  echo "== update-initramfs -u -k $kver"
  update-initramfs -u -k "$kver"
  listing="$(lsinitramfs "$initrd" 2>/dev/null || true)"
  for bin in fsck fsck.ext4 logsave; do
    if grep -qE "(^|/)s?bin/${bin//./\\.}\$" <<<"$listing"; then
      echo "   ok: $bin"
    else
      echo "   MISSING: $bin in $initrd"; fail=1
    fi
  done
done
exit $fail
