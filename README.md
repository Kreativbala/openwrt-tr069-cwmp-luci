# OpenWrt 25.12.6 — TR-069 / TR-181 + STUN + WoL + VPN Clean Build (`Xiaomi AX3000T` & `aarch64_cortex-a53`)

**[🇷🇺 Русский](#русский) | [🇬🇧 English](#english)**

---

<a id="русский"></a>
## 🇷🇺 Русский

«Пустая» (полностью очищенная от любых учётных данных, ключей VPN, Wi-Fi паролей и личных настроек) модифицированная прошивка и набор пакетов на базе **OpenWrt 25.12.6** (`r33311-981c978eff`, ядро `6.12.112`) для **Xiaomi Mi Router AX3000T** (`xiaomi_mi-router-ax3000t`, `mediatek/filogic`), а также установщик [`install.sh`](install.sh) для любых устройств `aarch64_cortex-a53` с OpenWrt `25.12.x`.

> **Гарантия чистоты:** в образе и репозитории **нет** пароля `root`, ключей `dropbear`, `tailscaled.state`, ключей WireGuard, SSID/паролей Wi-Fi, логинов PPPoE, адресов ACS/STUN и персональных MAC-адресов. На первом запуске роутер автоматически считывает свой собственный серийный номер (`/dev/mtd2` `Bdata`) и базовый MAC, а службы **TR-069 (`icwmpd`)**, **STUN (`stunc`)**, **Adblock-fast** и **SQM** оставлены выключенными до ввода ваших данных.

### 1. Что входит в модифицированную сборку

| Категория | Пакеты / компоненты | Назначение |
| :--- | :--- | :--- |
| **TR-069 / TR-181 + STUN** | 19 пропатченных `.apk` (`icwmp`, `stunc`, `bbfdmd`, `bbf_configmngr`, `dm-service`, `dhcpmngr`, `firewallmngr`, `wifimngr`, `ethmngr`, `hostmngr`, `netmngr`, `sysmngr`, `lib*`) | Полный стек CWMP/TR-069 + TR-181 (`Device.*`) с совместимостью под `firewall4` (`nftables`) |
| **Веб-интерфейс и тема** | [`luci-app-cwmp`](luci-app-cwmp/) (`cwmp.js`, ACL, меню) + `luci-ssl` + **Argon `3.1.2-r1`** (`luci-theme-argon`, `luci-app-argon-config`, `luci-i18n-argon-config-ru` в [`packages/noarch/`](packages/noarch/)) + `luci-i18n-*-ru` | Раздел **Службы → TR-069 (CWMP)** в LuCI по HTTPS + современная тема Argon по умолчанию |
| **Wake-on-LAN (LAN + TR-069)** | `etherwake`, `wakeonlan`, `luci-app-wol`, [`tr069-wol.sh`](scripts/tr069-wol.sh), [`wol_watcher`](scripts/wol_watcher), [`99-wol-arp`](scripts/99-wol-arp) | Локальное пробуждение из LuCI + удалённое через `Device.DeviceInfo.ProvisioningCode` или Directed Broadcast `<LAN>.254:9` по VPN |
| **VPN (пустые, без ключей)** | `tailscale` (с [`tailscale.init`](scripts/tailscale.init): `GOGC=30`, `GOMEMLIMIT=25MiB`), `wireguard-tools`, `luci-proto-wireguard`, `openconnect`, `luci-proto-openconnect` | Готовы к вводу ваших ключей; лимит памяти защищает 256 МБ ОЗУ AX3000T от OOM |
| **Фильтрация и QoS** | `adblock-fast` + `luci-app-adblock-fast`, `sqm-scripts` + `luci-app-sqm` | Блокировка рекламы DNS и CAKE QoS против bufferbloat (отключены по умолчанию) |
| **Мониторинг и утилиты** | `collectd` + `collectd-mod-thermal` + `luci-app-statistics`, `ddns-scripts`, `miniupnpd-nftables`, `udpxy`, `igmpproxy`, `owut`, `ip-full`, GNU `grep`/`sed`, `gawk`, `flock`, `coreutils-sort`, `coreutils-timeout`, `curl`, `tcpdump`, `mc` | Графики температуры/CPU/Wi-Fi/трафика, DDNS, UPnP, IPTV UDP-proxy и полноценные CLI-утилиты вместо урезанных апплетов BusyBox |

Подробное описание 5 кастомных C-патчей (`bbfdm`, `wifimngr`, `stunc`, `firewallmngr`, `dhcpmngr`) вынесено в [`patches/README.md`](patches/README.md).

---

### 2. Готовый образ `.bin` (Xiaomi Mi Router AX3000T)

Готовая прошивка прикреплена к [**GitHub Releases**](https://github.com/Kreativbala/openwrt-tr069-cwmp-luci/releases):

- **Файл:** `openwrt-25.12.6-tr069-clean-mediatek-filogic-xiaomi_mi-router-ax3000t-squashfs-sysupgrade.bin`
- **Размер:** `28 836 128` байт (`~27.5 MiB`, полный состав из 324 пакетов)
- **SHA-256:** `ab9d2012c39b8fff18bbfcab99cec4f198bb71677c21e12364ea8a68f92d0363`
- **Профиль:** `xiaomi_mi-router-ax3000t` (стандартная разметка флеш-памяти OpenWrt для AX3000T)

#### Вариант A: на роутере уже установлен OpenWrt (стандартная разметка `xiaomi,mi-router-ax3000t`)
1. Скачайте `.bin` и `sha256sums.txt` из Releases и проверьте контрольную сумму (`sha256sum -c sha256sums.txt`).
2. Прошейте **без сохранения старых настроек**:
   - Через LuCI: **Система → Резервная копия / Перепрошивка → Прошить новый образ**, **снимите галочку «Сохранять настройки»** и выберите `.bin`.
   - Или по SSH:
     ```sh
     sysupgrade -n /tmp/openwrt-25.12.6-tr069-clean-mediatek-filogic-xiaomi_mi-router-ax3000t-squashfs-sysupgrade.bin
     ```

#### Вариант B: роутер сейчас на заводской прошивке Xiaomi (MiWiFi)
> ⚠️ **Нельзя прошивать `sysupgrade.bin` напрямую поверх стокового интерфейса Xiaomi.**
1. Откройте доступ по SSH и выполните первый шаг установки официального OpenWrt `25.12.6` (`openwrt-25.12.6-mediatek-filogic-xiaomi_mi-router-ax3000t-initramfs-factory.ubi`) по официальной инструкции [OpenWrt Wiki для Xiaomi Mi Router AX3000T](https://openwrt.org/toh/xiaomi/ax3000t).
2. После загрузки в OpenWrt `initramfs` (по адресу `192.168.1.1`) установите наш `.bin` командой `sysupgrade -n` или через LuCI.

> Для разметки **OpenWrt U-Bootmod** (`xiaomi_mi-router-ax3000t-ubootmod`) соберите `.itb` самостоятельно скриптом сборки (см. раздел 4).

---

### 3. Установка пакетов на уже работающий OpenWrt `25.12.x` (`install.sh`)

Подходит для любого роутера с OpenWrt `25.12` на архитектуре **`aarch64_cortex-a53`**:

```sh
git clone https://github.com/Kreativbala/openwrt-tr069-cwmp-luci.git
scp -r openwrt-tr069-cwmp-luci root@192.168.1.1:/tmp/
ssh root@192.168.1.1 "cd /tmp/openwrt-tr069-cwmp-luci && chmod +x install.sh && ./install.sh"
```

Скрипт установит все 19 `.apk`-пакетов TR-069 + 3 `.apk` темы Argon (`--allow-untrusted`), добавит LuCI-страницу TR-069, скрипты WoL (`tr069-wol.sh`, `wol_watcher`, `99-wol-arp`), пропишет `board-db` из `/dev/mtd2`/MAC, очистит несовместимые с `fw4` include-ы (`firewall.hosts`, `firewall.cwmp`) и оставит конфиги пустыми до вашей настройки (уже существующий `cwmp.acs.url` не перезаписывается).

---

### 4. Самостоятельная сборка `.bin` из репозитория (`imagebuilder/`)

Требуется Linux x86_64 и [OpenWrt 25.12.6 ImageBuilder для `mediatek/filogic`](https://downloads.openwrt.org/releases/25.12.6/targets/mediatek/filogic/):

```sh
wget https://downloads.openwrt.org/releases/25.12.6/targets/mediatek/filogic/openwrt-imagebuilder-25.12.6-mediatek-filogic.Linux-x86_64.tar.zst
tar --zstd -xf openwrt-imagebuilder-25.12.6-mediatek-filogic.Linux-x86_64.tar.zst

git clone https://github.com/Kreativbala/openwrt-tr069-cwmp-luci.git
cd openwrt-tr069-cwmp-luci
./imagebuilder/build-ax3000t.sh ../openwrt-imagebuilder-25.12.6-mediatek-filogic.Linux-x86_64 xiaomi_mi-router-ax3000t
```

Для `ubootmod` передайте второй аргумент `xiaomi_mi-router-ax3000t-ubootmod`. Набор включаемых пакетов редактируется в [`imagebuilder/packages.list`](imagebuilder/packages.list), оверлей-файлы лежат в [`imagebuilder/files/`](imagebuilder/files/).

---

### 5. Что нужно прописать и настроить после прошивки (чек-лист)

После первой загрузки роутер доступен по адресу **`http://192.168.1.1`** (или **`https://192.168.1.1`**, пользователь `root`, **пароль пустой**). Рекомендуется настраивать по пунктам ниже:

#### Шаг 1. Задайте пароль `root` и доступ по SSH
- **LuCI:** `Система → Администрирование → Пароль маршрутизатора` (и при желании вкладка `SSH-ключи`).
- **CLI:**
  ```sh
  passwd
  ```

#### Шаг 2. Интернет (`WAN` / PPPoE / DHCP) и подсеть `LAN`
- **LuCI:** `Сеть → Интерфейсы → wan → Изменить`.
  - Если у провайдера **PPPoE**: смените протокол на `PPPoE`, введите **логин** и **пароль** (`PAP/CHAP`). При необходимости добавьте VLAN-тег в `Устройства` (например `wan.<VLAN_ID>`).
  - Если нужна другая подсеть `LAN` (например `192.168.0.1` вместо `192.168.1.1`): измените IPv4-адрес на интерфейсе `lan`. Хук [`99-wol-arp`](scripts/99-wol-arp) сам вычислит `<ваша_подсеть>.254` при подъёме `lan`.
- **CLI (пример для PPPoE):**
  ```sh
  uci set network.wan.proto='pppoe'
  uci set network.wan.username='ваш_pppoe_логин'
  uci set network.wan.password='ваш_pppoe_пароль'
  uci commit network && /etc/init.d/network reload
  ```

#### Шаг 3. Настройте Wi-Fi (2.4 ГГц и 5 ГГц)
> ⚠️ По умолчанию радиомодули выключены или открыты до настройки безопасности, а выбор региона открывает полную таблицу каналов/мощности и 802.11ax (Wi-Fi 6).
- **LuCI:** `Сеть → Беспроводная сеть`:
  1. У каждого радиомодуля (`radio0` — 2.4 ГГц, `radio1` — 5 ГГц) во вкладке **Дополнительные настройки** укажите **Код страны** (например `RU`, `KG`, `DE`, `US`), ширину канала (`20MHz` для 2.4 ГГц, `80MHz` или `160MHz` для 5 ГГц).
  2. Укажите **ESSID** (имя сети).
  3. Во вкладке **Безопасность беспроводной сети** выберите **WPA2-PSK** или **WPA2-PSK/WPA3-SAE смешанный** (рекомендуется) и задайте пароль (от 8 символов).
  4. Нажмите **Включить** для обеих сетей и **Сохранить и применить**.

#### Шаг 4. Подключите TR-069 (CWMP) и STUN (если используете ACS, например GenieACS / Odoo)
- **LuCI:** `Службы → TR-069 (CWMP)`:
  - Вкладка **ACS & Periodic Inform**:
    - `ACS URL`: адрес вашего сервера, например `https://acs.yourdomain.com:7547` (или `http://IP:7547`)
    - `ACS Username` / `ACS Password`: учётные данные для авторизации на ACS
    - `Periodic Inform Enable`: **вкл**, `Periodic Inform Interval`: `300` (секунд)
  - Вкладка **CPE (Local Agent)**:
    - `Enable CWMP`: **вкл**
    - `CPE Username` / `CPE Password`: учётные данные, с которыми ACS делает Connection Request на роутер
    - `Connection Request Port`: `7547`
    - Поля `Manufacturer`, `OUI`, `Model Name`, `Product Class`, `Serial Number`, `Software Version` уже заполняются автоматически при первом старте.
  - Вкладка **STUN (NAT Traversal)** *(если роутер за NAT/CGNAT провайдера или с серым IP)*:
    - `Enable STUN`: **вкл**
    - `STUN Server Address`: IP или домен вашего STUN/ACS-сервера
    - `STUN Server Port`: `3478`
    - `STUN Username` / `STUN Password`: при наличии авторизации на STUN
    - `Min Keepalive` / `Max Keepalive`: `30` / `120`
- **Фаервол для прямого Connection Request (только если не используется STUN и у роутера белый IP):**
  Не открывайте порт `7547` для всего интернета — ограничьте доступ только IP-адресом вашего ACS в `Сеть → Межсетевой экран → Правила для трафика` (или через CLI):
  ```sh
  uci set firewall.cwmp_cr=rule
  uci set firewall.cwmp_cr.name='Allow-TR069-ConnectionRequest'
  uci set firewall.cwmp_cr.src='wan'
  uci add_list firewall.cwmp_cr.proto='tcp'
  uci add_list firewall.cwmp_cr.proto='udp'
  uci set firewall.cwmp_cr.dest_port='7547'
  uci set firewall.cwmp_cr.src_ip='IP_ВАШЕГО_ACS'
  uci set firewall.cwmp_cr.target='ACCEPT'
  uci commit firewall && /etc/init.d/firewall restart
  ```
- **Запуск сервисов TR-069 после заполнения настроек:**
  ```sh
  /etc/init.d/stunc enable && /etc/init.d/stunc restart
  /etc/init.d/icwmpd enable && /etc/init.d/icwmpd restart
  ```

#### Шаг 5. Tailscale *(опционально)*
В прошивке уже установлен `tailscale` и прописаны ограничения памяти (`GOGC=30`, `GOMEMLIMIT=25MiB`), но авторизация пустая:
```sh
tailscale up
# Если нужен доступ к домашней подсети 192.168.1.0/24 или передача WoL-пакетов:
tailscale up --advertise-routes=192.168.1.0/24
```
Затем добавьте интерфейс `tailscale0` (логическое имя в LuCI или `list device 'tailscale0'` / `list network`) в нужную зону фаервола (`lan` или отдельную зону VPN) в `Сеть → Межсетевой экран`.

#### Шаг 6. WireGuard и OpenConnect *(опционально)*
- **WireGuard (`Сеть → Интерфейсы → Добавить новый интерфейс → Протокол WireGuard VPN`):**
  1. Сгенерируйте ключевую пару (кнопка в LuCI или `wg genkey | tee priv | wg pubkey > pub`).
  2. Укажите локальный IP туннеля и добавьте peer (публичный ключ сервера, Endpoint `host:port`, `Allowed IPs`).
  3. Привяжите интерфейс к зоне фаервола (`lan` или своей VPN-зоне).
- **OpenConnect (`Сеть → Интерфейсы → Добавить новый интерфейс → OpenConnect (CISCO AnyConnect)`):**
  Укажите адрес VPN-сервера, порт, логин/пароль или клиентский сертификат и назначьте нужную зону фаервола.
- **Тема Argon (`Система → Конфигурация Argon`):** тема Argon установлена и активна по умолчанию (светлая/тёмная схема и фон настраиваются в LuCI).

#### Шаг 7. Wake-on-LAN (пробуждение ПК локально и удалённо)
1. **В самом ПК** в BIOS/UEFI и сетевой карте должен быть включён Wake-on-LAN / Magic Packet.
2. **Локально из LuCI:** `Службы → Пробуждение по сети (Wake on LAN)` → выберите интерфейс `br-lan` и MAC/хост ПК (широковещательный флаг `-b` уже включён по умолчанию).
3. **Удалённо через TR-069 (ACS):** запишите MAC-адрес целевого ПК (`AA:BB:CC:DD:EE:FF`) в параметр `Device.DeviceInfo.ProvisioningCode` и отправьте Connection Request. Хук `bbf_configmngr` / демон `wol_watcher` трижды отправит широковещательный Magic Packet через `etherwake -b -i br-lan` и запишет ответ `WOL_OK:AA:BB:CC:DD:EE:FF` обратно в `ProvisioningCode`. Перед следующим запуском с ACS нужно сначала сбросить `ProvisioningCode` (например в `00:00:00:00:00:00`).
4. **Удалённо по VPN (UDP порт 9):** `99-wol-arp` автоматически держит статическую ARP-запись `<ваша_LAN_подсеть>.254 → ff:ff:ff:ff:ff:ff` на `br-lan`. Отправляя UDP Magic Packet (порт `9`) с VPN-клиента или сервера на адрес `.254` вашей LAN-подсети (например `192.168.1.254` или `192.168.0.254`), вы разбудите нужный ПК без открытия портов на WAN.

#### Шаг 8. Adblock-fast, SQM QoS и графики температуры *(опционально)*
- **Adblock (`Службы → Adblock-fast`):** отключён по умолчанию. Перед включением добавьте домен вашего ACS в **Allowed Domains**, выберите нужные блок-листы (например HaGeZi / OISD Light — с учётом 256 МБ ОЗУ AX3000T) и нажмите Включить.
- **SQM QoS (`Сеть → Управление очередями SQM`):** отключён по умолчанию. При необходимости включите на WAN-интерфейсе (`wan` или `pppoe-wan`), выберите дисциплину `cake`, скрипт `piece_of_cake.qos` и задайте `90–95%` от реальной скорости тарифа в `кбит/с` (Download/Upload). **Примечание:** программный SQM на CPU частично отключает аппаратный flow offloading (`flow_offloading_hw`) для шейпируемого трафика.
- **Графики и температура (`Статистика → Графики`):** `collectd` с плагинами CPU, Interface, Wireless, Load, Memory, Thermal уже настроен и собирает метрики в `/tmp/rrd` (RAM).

---

<a id="english"></a>
## 🇬🇧 English

A clean, credential-free ("empty") **OpenWrt 25.12.6** (`r33311-981c978eff`, kernel `6.12.112`) firmware build & package repository for **Xiaomi Mi Router AX3000T** (`xiaomi_mi-router-ax3000t`, `mediatek/filogic`), plus a standalone installer [`install.sh`](install.sh) for `aarch64_cortex-a53` OpenWrt `25.12.x` routers.

> **Zero Secrets Included:** No `root` password, SSH keys, Tailscale state, WireGuard keys, Wi-Fi passwords, PPPoE credentials, ACS/STUN URLs/passwords, or personal MACs are present in the image or Git repository. At first boot, [`05-tr069-board-db`](scripts/05-tr069-board-db) dynamically reads each router's own serial number from `/dev/mtd2` (`Bdata`) and base MAC, while **TR-069 (`icwmpd`)**, **STUN (`stunc`)**, **Adblock-fast**, and **SQM** remain disabled until you enter your own settings.

### 1. Included Stack
- **TR-069 / TR-181 + STUN & Argon UI:** All 19 patched `aarch64_cortex-a53` `.apk` packages (`icwmp`, `stunc`, `bbfdmd`, `bbf_configmngr`, `dm-service`, `dhcpmngr`, `firewallmngr`, `wifimngr`, `ethmngr`, `hostmngr`, `netmngr`, `sysmngr`, `lib*`), **Argon Theme `3.1.2-r1`** (`luci-theme-argon`, `luci-app-argon-config`, `luci-i18n-argon-config-ru` in [`packages/noarch/`](packages/noarch/)), and LuCI **Services → TR-069 (CWMP)** view (`luci-app-cwmp`). See [`patches/README.md`](patches/README.md) for all 5 custom C patches.
- **Wake-on-LAN:** `etherwake` (`br-lan` + broadcast preconfigured), `wakeonlan`, `luci-app-wol`, [`tr069-wol.sh`](scripts/tr069-wol.sh) (triggers via `Device.DeviceInfo.ProvisioningCode` -> `WOL_OK:<MAC>`), `wol_watcher` procd service, `bbf_configmngr` hooks, and dynamic [`99-wol-arp`](scripts/99-wol-arp) (`<LAN_SUBNET>.254 -> ff:ff:ff:ff:ff:ff`).
- **VPN (empty / unauthenticated):** `tailscale` (tuned via [`tailscale.init`](scripts/tailscale.init) with `GOGC=30` & `GOMEMLIMIT=25MiB` for 256 MB RAM devices), `wireguard-tools`, `luci-proto-wireguard`, `openconnect`, `luci-proto-openconnect`.
- **Filtering, QoS & Monitoring:** `adblock-fast`, `sqm-scripts` (CAKE), `collectd` + `collectd-mod-thermal` + `luci-app-statistics`, `ddns-scripts`, `miniupnpd-nftables`, `udpxy`, `igmpproxy`, `luci-ssl`, Russian UI translations (`luci-i18n-*-ru`), `attendedsysupgrade` / `owut`.
- **Full CLI Utilities:** `ip-full`, GNU `grep`, GNU `sed`, `gawk`, `flock`, `coreutils-sort`, `coreutils-timeout`, `curl`, `tcpdump`, `mc`.

### 2. Installation Options
1. **Flash Pre-built `.bin` (Xiaomi AX3000T)** from [GitHub Releases](https://github.com/Kreativbala/openwrt-tr069-cwmp-luci/releases):
   - File: `openwrt-25.12.6-tr069-clean-mediatek-filogic-xiaomi_mi-router-ax3000t-squashfs-sysupgrade.bin` (`28,836,128` bytes, 324 packages, SHA-256: `ab9d2012c39b8fff18bbfcab99cec4f198bb71677c2b762ef609936f86ea3a290`).
   - **Already on OpenWrt (stock flash layout):** Flash via LuCI (`Backup / Flash Firmware`, uncheck **Keep settings**) or SSH (`sysupgrade -n ...sysupgrade.bin`).
   - **On stock Xiaomi MiWiFi firmware:** First install official OpenWrt `25.12.6` `initramfs-factory.ubi` per the [OpenWrt AX3000T Wiki](https://openwrt.org/toh/xiaomi/ax3000t), then `sysupgrade -n` this `.bin`.
2. **Install onto existing OpenWrt `25.12.x` (`aarch64_cortex-a53`):** Run `./install.sh` from the cloned repo on the router.
3. **Rebuild locally with ImageBuilder:** Run `./imagebuilder/build-ax3000t.sh <path-to-openwrt-25.12.6-mediatek-filogic-imagebuilder> [xiaomi_mi-router-ax3000t|xiaomi_mi-router-ax3000t-ubootmod]`.

### 3. Required Post-Install Configuration Checklist
1. **Root Password & SSH:** Connect to `http(s)://192.168.1.1` (`root`, empty password) → **System → Administration** (`passwd`).
2. **WAN / LAN:** **Network → Interfaces** → set `wan` PPPoE/DHCP/VLAN; optionally change `lan` IP (e.g. `192.168.0.1`).
3. **Wi-Fi:** **Network → Wireless** → set **Country Code**, ESSID, **WPA2-PSK** or **WPA2/WPA3 Mixed** passphrase, enable `radio0` & `radio1`.
4. **TR-069 & STUN:** **Services → TR-069 (CWMP)** → fill ACS URL, ACS/CPE credentials, enable CWMP (`300s` Inform interval recommended), and configure STUN (`3478`, keepalive `30`/`120`) **or** add a WAN firewall rule allowing TCP `7547` exclusively from your ACS server IP; then enable/start `stunc` and `icwmpd`.
5. **VPN (Optional):** Run `tailscale up` over SSH, or configure WireGuard / OpenConnect under **Network → Interfaces**, and attach the interface to the `lan` or a custom VPN firewall zone. Argon appearance can be customized under **System → Argon Config**.
6. **Wake-on-LAN (Optional):** Enable WoL in PC BIOS/NIC; wake locally in **Services → Wake on LAN**, via TR-069 by setting `Device.DeviceInfo.ProvisioningCode` to the target MAC (`WOL_OK:<MAC>` confirms execution), or via VPN UDP port `9` aimed at `<LAN_SUBNET>.254`.
7. **Adblock-fast / SQM (Optional):** Both start disabled. Whitelist your ACS domain before enabling `adblock-fast`; configure `cake` / `piece_of_cake.qos` speeds (`kbit/s`) under **Network → SQM QoS** if desired.

## License / Лицензия

GPLv2 / Apache-2.0 — upstream components retain their respective OpenWrt / IOPSYS licenses. See [`LICENSE`](LICENSE).
