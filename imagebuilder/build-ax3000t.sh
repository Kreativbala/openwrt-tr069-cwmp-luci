#!/bin/sh
# Build a clean, credential-free OpenWrt 25.12.6 firmware image (.bin)
# for Xiaomi Mi Router AX3000T with TR-069, STUN, WoL, Tailscale, WireGuard,
# adblock-fast, SQM, collectd+thermal, and full CLI tools preinstalled.
#
# Usage:
#   ./build-ax3000t.sh /path/to/openwrt-imagebuilder-25.12.6-mediatek-filogic.Linux-x86_64 [profile]
# Example:
#   ./build-ax3000t.sh ~/openwrt-imagebuilder-25.12.6-mediatek-filogic.Linux-x86_64 xiaomi_mi-router-ax3000t

set -eu

IB_DIR="${1:-}"
PROFILE="${2:-xiaomi_mi-router-ax3000t}"
SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
REPO_DIR=$(CDPATH= cd -- "$SCRIPT_DIR/.." && pwd)

if [ -z "$IB_DIR" ] || [ ! -d "$IB_DIR" ]; then
	echo "Usage: $0 <path-to-openwrt-imagebuilder-25.12.6-mediatek-filogic> [profile]" >&2
	exit 1
fi

IB_DIR=$(CDPATH= cd -- "$IB_DIR" && pwd)
FILES_DIR="$SCRIPT_DIR/files"
PKG_LIST="$SCRIPT_DIR/packages.list"
CUSTOM_APKS="$REPO_DIR/packages/aarch64_cortex-a53"
NOARCH_APKS="$REPO_DIR/packages/noarch"

if [ ! -d "$CUSTOM_APKS" ]; then
	echo "ERROR: Missing custom APKs directory: $CUSTOM_APKS" >&2
	exit 1
fi

PACKAGES=$(sed 's/#.*$//' "$PKG_LIST" | tr '\r\n' '  ' | xargs)

echo "=== Staging custom APKs into ImageBuilder packages/ ==="
cp -f "$CUSTOM_APKS"/*.apk "$IB_DIR/packages/"
if [ -d "$NOARCH_APKS" ] && ls "$NOARCH_APKS"/*.apk >/dev/null 2>&1; then
	cp -f "$NOARCH_APKS"/*.apk "$IB_DIR/packages/"
fi

# Force fresh APK index once signing key exists so all 19 custom APKs are indexed
make -C "$IB_DIR" -s _check_keys
rm -f "$IB_DIR/packages/packages.adb"

echo "=== Preparing normalized overlay permissions ==="
find "$FILES_DIR" -type d -exec chmod 755 {} +
find "$FILES_DIR" -type f -exec chmod 644 {} +
chmod 755 "$FILES_DIR/etc/uci-defaults/"* \
          "$FILES_DIR/etc/init.d/"* \
          "$FILES_DIR/etc/hotplug.d/iface/"* \
          "$FILES_DIR/usr/bin/tr069-wol.sh" \
          "$FILES_DIR/usr/share/hostmngr/hosts_acl.sh"

echo "=== Building OpenWrt 25.12.6 image for $PROFILE ==="
make -C "$IB_DIR" image \
	PROFILE="$PROFILE" \
	PACKAGES="$PACKAGES" \
	FILES="$FILES_DIR" \
	ADD_LOCAL_KEY=1 \
	EXTRA_IMAGE_NAME="tr069-clean"

echo "=== Output firmware files ==="
ls -lh "$IB_DIR/bin/targets/mediatek/filogic/"*"$PROFILE"*
