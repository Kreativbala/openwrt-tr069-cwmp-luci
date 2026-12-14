# Custom C Patches (OpenWrt 25.12 / `feed-iopsys`)

These patches were applied when compiling the 19 `aarch64_cortex-a53` `.apk` packages in [`packages/aarch64_cortex-a53/`](../packages/aarch64_cortex-a53/).

| Package | Patch | Purpose |
| :--- | :--- | :--- |
| `bbfdm` (`libbbfdm-api1.0`) | [`999-allow-cwmp-secure.patch`](bbfdm/999-allow-cwmp-secure.patch) | Allows ACS to read `DM_FLAG_SECURE` parameters (such as Wi-Fi passphrases) over TR-069/CWMP when required by self-hosted ACS/CRM portals. **Security note:** Use HTTPS/VPN/firewall-restricted ACS access because sensitive values are returned to the ACS. |
| `wifimngr` | [`999-ssid-compat-params.patch`](wifimngr/999-ssid-compat-params.patch) | Adds compatibility TR-181 parameters under `Device.WiFi.SSID.{i}.`: `KeyPassphrase`, `SSIDAdvertisementEnabled`, `OperatingFrequencyBand`, `Standard`, `Channel`, and `AutoChannelEnable` mapped directly to UCI `wireless`. |
| `stunc` | [`001-fix-edge-trigger-and-binding-notify.patch`](stunc/001-fix-edge-trigger-and-binding-notify.patch) | Removes `ULOOP_EDGE_TRIGGER` (drains UDP socket in a loop to prevent dropped STUN/Connection Request packets) and triggers `ubus call tr069 inform '{"event":"4 VALUE CHANGE"}'` whenever the mapped `UDPConnectionRequestAddress` changes. |
| `firewallmngr` | [`001-fw4-compat.patch`](firewallmngr/001-fw4-compat.patch) | Fixes `Device.NAT.PortMapping.{i}.` compatibility with OpenWrt `firewall4` (`nftables`): sets `src='wan'`, reads real `enabled` state, stops emitting legacy fw3 `include /etc/firewall.portmapping`, and avoids writing `src_dip='*'` which breaks `fw4` NFT DNAT rules. |
| `dhcpmngr` | [`001-sync-luci-static-hosts.patch`](dhcpmngr/001-sync-luci-static-hosts.patch) | Exposes static DHCP leases (`config host` in `/etc/config/dhcp`) created manually via LuCI/UCI/SSH under `Device.DHCPv4.Server.Pool.{i}.StaticAddress.{i}.` even without pre-existing `dmmap` metadata or `dhcp_pool` tags. |
