#!/bin/sh
# Installer for TR-069 / TR-181 (icwmp + stunc + bbfdm + LuCI UI + WoL over TR-069)
# Compatible with OpenWrt 25.12 (APK package manager, aarch64_cortex-a53)

set -e
SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)

echo "=== Installing custom TR-069/TR-181 APK packages ==="
if [ ! -d "$SCRIPT_DIR/packages/aarch64_cortex-a53" ]; then
	echo "ERROR: packages/aarch64_cortex-a53 not found!"
	exit 1
fi

# Install packages cleanly without rewriting existing configs; allow-untrusted needed for self-built APKs
if [ -d "$SCRIPT_DIR/packages/noarch" ] && ls "$SCRIPT_DIR"/packages/noarch/*.apk >/dev/null 2>&1; then
	apk add --allow-untrusted "$SCRIPT_DIR"/packages/aarch64_cortex-a53/*.apk "$SCRIPT_DIR"/packages/noarch/*.apk
else
	apk add --allow-untrusted "$SCRIPT_DIR"/packages/aarch64_cortex-a53/*.apk
fi

echo "=== Installing LuCI TR-069 web interface ==="
mkdir -p /www/luci-static/resources/view \
         /usr/share/luci/menu.d \
         /usr/share/rpcd/acl.d
cp "$SCRIPT_DIR/luci-app-cwmp/htdocs/luci-static/resources/view/cwmp.js" /www/luci-static/resources/view/
cp "$SCRIPT_DIR/luci-app-cwmp/root/usr/share/luci/menu.d/luci-app-cwmp.json" /usr/share/luci/menu.d/
cp "$SCRIPT_DIR/luci-app-cwmp/root/usr/share/rpcd/acl.d/luci-app-cwmp.json" /usr/share/rpcd/acl.d/

echo "=== Installing Wake-on-LAN & helper scripts ==="
mkdir -p /usr/bin /etc/init.d /etc/hotplug.d/iface
cp "$SCRIPT_DIR/scripts/tr069-wol.sh" /usr/bin/tr069-wol.sh
chmod 755 /usr/bin/tr069-wol.sh
cp "$SCRIPT_DIR/scripts/wol_watcher" /etc/init.d/wol_watcher
chmod 755 /etc/init.d/wol_watcher
cp "$SCRIPT_DIR/scripts/99-wol-arp" /etc/hotplug.d/iface/99-wol-arp
chmod 755 /etc/hotplug.d/iface/99-wol-arp

echo "=== Applying board-db, fw4 fixes, WoL hooks, and clean defaults ==="
/bin/sh "$SCRIPT_DIR/scripts/05-tr069-board-db"
/bin/sh "$SCRIPT_DIR/scripts/zzz-tr069-setup"

echo "=== Clearing LuCI cache and restarting services ==="
rm -rf /tmp/luci-indexcache* /tmp/luci-modulecache/* 2>/dev/null || true
/etc/init.d/rpcd restart 2>/dev/null || true
/etc/init.d/uhttpd restart 2>/dev/null || true
/etc/init.d/bbf_configd enable 2>/dev/null || true
/etc/init.d/bbf_configd restart 2>/dev/null || true
/etc/init.d/bbfdmd enable 2>/dev/null || true
/etc/init.d/bbfdmd restart 2>/dev/null || true
/etc/init.d/bbfdm.services enable 2>/dev/null || true
/etc/init.d/bbfdm.services restart 2>/dev/null || true
/etc/init.d/wol_watcher enable 2>/dev/null || true
/etc/init.d/wol_watcher restart 2>/dev/null || true

if [ "$(uci -q get stunc.stunc.enabled)" = "1" ]; then
	/etc/init.d/stunc enable 2>/dev/null || true
	/etc/init.d/stunc restart 2>/dev/null || true
fi
if [ "$(uci -q get cwmp.cpe.enable)" = "1" ]; then
	/etc/init.d/icwmpd enable 2>/dev/null || true
	/etc/init.d/icwmpd restart 2>/dev/null || true
fi

echo "=== Done! Configure TR-069 & STUN in LuCI -> Services -> TR-069 (CWMP). ==="
