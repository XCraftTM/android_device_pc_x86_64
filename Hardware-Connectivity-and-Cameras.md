Wi-Fi adapters (including Broadcom `wl`/`b43` firmware and USB modeswitch), Bluetooth stacks and on-device firmware downloads, LTE/GNSS cellular modems, and USB, Intel IPU3/IPU6 and MacBook FaceTime HD cameras.

**Contents**

- [Wi-Fi](#wi-fi)
- [Bluetooth](#bluetooth)
- [Mobile data and GPS](#mobile-data-and-gps)
- [Cameras](#cameras)

---

## Wi-Fi

| Area | Summary |
|---|---|
| **Drivers & Hotspot** | `nl80211` + `hostapd` hotspot (automatically restores Wi-Fi station when hotspot stops); Ethernet tile replaces Wi-Fi when no wireless radio is present |
| **Wi-Fi Direct (P2P)** | Off by default; enable in **Settings > Network & internet > Internet > Network preferences** (or `pc.wifi=direct`) on supported radios (Intel, ath9k–12k, mt76, brcmfmac) |
| **USB Wi-Fi dongles** | `pc-usb-modeswitch` automatically switches Realtek "driver CD" dongles (`0bda:1a2b`, `0bda:a192`) into Wi-Fi mode |
| **Broadcom (`brcmfmac` / `b43` / `wl`)** | All Linux Broadcom families included; `b43` 802.11n firmware downloads automatically on-device over unmetered network (`pc-b43-firmware.sh`) |
| **Wi-Fi power saving** | On by default; disable in **Settings > Network & internet > Internet > Network preferences** if streaming/gaming lags |

<details>
<summary>Full Wi-Fi, Broadcom <code>wl</code>/<code>b43</code> firmware, license & Vendor HAL details</summary>

- **Wi-Fi**: nl80211 without a vendor HAL; the framework adds `wlan0` (Marvell's interface is renamed to it).
  The Wi-Fi hotspot runs on `hostapd` (`BOARD_HOSTAPD_DRIVER`, package `hostapd`) with its AIDL service
  `IHostapd/default`; without it the hotspot cannot start or change its settings.
  With no vendor HAL there is no Wi-Fi plus hotspot concurrency: starting the hotspot tears the station down, and
  our `packages/modules/Wifi` makes the framework tell the client mode manager, so Wi-Fi starts again when the
  hotspot stops.
  Most PC adapters have no hardware PNO (scheduled scan), so a PNO scan with the screen off gets "not supported".
  Our `packages/modules/Wifi` stops the framework from retrying that refusal: it set a wake alarm 2 s ahead
  five times in a row, and the kernel aborts every suspend attempted while a wake alarm is less than 2 s away
  (alarmtimer `-EBUSY`), so a PC whose Wi-Fi dropped while it slept went through five failed suspends, each a full
  device suspend and resume, after every such wake (#351). Other PNO failures (busy, timeout) are still retried.
  P2P is off on `wlan0` (`wifi/wpa_supplicant_overlay.conf`): on adapters without a dedicated P2P device
  (ath9k, mwifiex, most USB adapters) the supplicant would otherwise register `wlan0` as its P2P interface
  and the framework could not add the station.
  **Wi-Fi Direct** (off by default; turned on by `/metadata/pc-wifi-direct` or `pc.wifi=direct` on the kernel
  command line, then a restart) does not touch `wlan0`: Android runs it on the supplicant's `p2p-dev-wlan0`
  (`wifi.direct.interface`), which the supplicant creates as an nl80211 P2P device, with its own config
  (`/data/vendor/wifi/wpa/p2p_supplicant.conf` plus `wifi/p2p_supplicant_overlay.conf`: a PC to other devices, each
  group on its own `p2p-wlan0-N` so the Wi-Fi connection stays up). `wifi/pc-wifi-features.sh`, run by
  `pc-drivers.sh` before the framework reads the feature list, keeps `android.hardware.wifi.direct` only when it is
  turned on and some radio lists a P2P device in `iw_vendor phy <phy> info` ("Supported interface modes"); otherwise
  it lays `wifi/pc-no-wifi-direct.xml` (unavailable-feature) over the file, as for Vulkan, and WifiP2pService never
  starts. Radios with a P2P device: iwlwifi, ath9k/ath10k/ath11k/ath12k, mt76 (MT7921, MT7922, MT7925), brcmfmac.
  Without one: rtw88/rtw89, mwifiex and most USB dongles. It waits up to 5 s for the radio of a PCI Wi-Fi card; a USB
  adapter plugged in later counts from the next boot. Results in `vendor.pc.wifi.p2p` and the kernel log
  (`pc-wifi-features:`). `wifi/PcTetheringOverlay` adds `p2p-wlan\d-.*` to Tethering's Wi-Fi Direct interfaces, the
  name of the supplicant's groups, so a device joined to the PC's group gets an address.
  **Vendor Wi-Fi HAL** (`PC_WIFI_HAL=true` at build time, off by default until it has passed the VM and real
  adapters): AOSP's `android.hardware.wifi-service` over `wifi/hal/` (`libwifi-hal-pc`), a generic nl80211 legacy
  HAL. `libwifi-hal` links AOSP's fallback table, whose init returns "not supported", so the service loads the
  library named in `/vendor/etc/wifi/vendor_hals/pc.xml`: no fork of `frameworks/opt/net/wifi`. From the radio
  behind `wlan0` (`NL80211_CMD_GET_WIPHY`) it reports the feature set (5 GHz, Passpoint when the driver sends action
  frames, Wi-Fi Direct, hotspot, NAN, TDLS, scan MAC randomization, hotspot with Wi-Fi on) and the interface
  concurrency matrix from the driver's interface combinations, with P2P only on a radio that has a P2P device. It
  adds and deletes extra interfaces (a hotspot on `wlan1` while `wlan0` stays connected, when the driver allows it),
  sets the regulatory domain from the framework's country code and reports the driver and firmware versions
  (ethtool). `WIFI_HAL_INTERFACE_COMBINATIONS` (BoardConfig) gives the chip mode the id the driver's matrix gets, so
  the chip never sits in a mode that no longer exists. With the HAL, `android.hardware.wifi.passpoint` ships too
  (masked by `pc-wifi-features.sh` when no radio has the `frame` command): only a vendor HAL reports Passpoint to
  the framework. MAC randomization of the connection stays off (`config_wifi_connected_mac_randomization_supported`
  is false in AOSP and not overlaid).
  **Wi-Fi Aware** (`PC_WIFI_AWARE=true` at build time, only with `PC_WIFI_HAL=true`, off by default) cannot work
  without the vendor HAL: `WifiAwareNativeManager.tryToGetAware` always gets the Aware interface from
  `HalDeviceManager.createNanIface`, and only then hands it to the mainline supplicant of the Wi-Fi APEX
  (`/apex/com.android.wifi/bin/wpa_supplicant_mainline`, used for Aware on a PC). The HAL's desktop path names the
  interface from `wifi.aware.interface=aware0-wlan0`; the mainline supplicant splits the name and creates `aware0` as an
  nl80211 NAN interface from its own `wlan0`, so the station has to run on the same daemon: in Android 17
  `SupplicantStaIfaceHal` and `SupplicantP2pIfaceHal` both pick the mainline supplicant whenever
  `config_wifiMainlineSupplicantEnabled` is true (`wifi/PcWifiAwareOverlay`), with no split between station and Aware.
  That is why it is a build switch of its own: every image without it keeps the vendor `wpa_supplicant`. Its config
  comes from `/system_ext/etc/wifi/wpa_supplicant_mainline_overlay.conf` and `p2p_supplicant_mainline_overlay.conf`
  (the same settings as the vendor overlays) on top of per-user files under
  `/data/misc_de|misc_ce/<user>/apexdata/com.android.wifi/mainline_supplicant/wpa/`. `config_supplicantAwareEnabled`
  is not overlayable and unused here, and `config_wifiAwareUseSupplicant` does not exist in this Wi-Fi module. On such
  an image `pc-wifi-features.sh` keeps `android.hardware.wifi.aware` only when it is turned on (`/metadata/pc-wifi-aware`
  or `pc.wifi=aware`, both opt-ins together as `pc.wifi=direct,aware`, then a restart) and some radio lists `NAN` among
  its interface modes (in kernel 7.2 only Intel BE200/BE201/BE202 with NAN firmware); otherwise it lays
  `wifi/pc-no-wifi-aware.xml` over the file. Every image records the result in `vendor.pc.wifi.nan`.
  `wifi/pc-radios.sh` turns Wi-Fi back on when a laptop's Wi-Fi key lifts the radio's hard block (Android does
  not follow rfkill) and restarts the supplicant. `rootdir/pc-drivers.sh` unblocks radios another system left
  blocked and loads the modules drivers ask for by name (`pc-modprobe.sh`).
  Radio keys: Linux's rfkill-input soft-blocks radios by itself on `KEY_RFKILL` (every radio), `KEY_WLAN` and
  `KEY_BLUETOOTH`, and Android does not follow: after an HP ZBook Studio G5's wireless key (`KEY_RFKILL` from
  `wireless-hotkey`, HPQ6001) Wi-Fi and Bluetooth stayed blocked until a restart. `wifi/pc-radio-keys` (init.pc.rc,
  from post-fs) keeps `/dev/rfkill` open with `RFKILL_IOCTL_NOINPUT`, which stops rfkill-input while it is open (what
  GNOME and KDE do), watches the input devices that report those keys or `SW_RFKILL_ALL`, and runs
  `pc-radios.sh key <rfkill|wlan|bluetooth|switch-off|switch-on>`, which flips Android's own switch (the one Quick
  Settings uses): airplane mode for `KEY_RFKILL` and a radio slider, Wi-Fi for `KEY_WLAN`, Bluetooth for
  `KEY_BLUETOOTH`. Android has no key code for these keys, so they cannot go through a key layout. A second press
  within a second is ignored (some HPs send the key from the keyboard and from HPQ6001). `logcat -s pc-radio-keys`.
  `pc-radios.sh presence` (service `pc-wifi-presence`, from boot) sets `vendor.pc.wifi.present` from
  `/sys/class/ieee80211`: the image declares Wi-Fi for every PC, so SystemUI reads this property to hide the Wi-Fi
  tile and status icon and to show an Ethernet tile on a PC without a Wi-Fi adapter. True at once, false only after 10 s
  without an adapter; a USB adapter plugged later turns it back to true.
  `usbmodeswitch/pc-usb-modeswitch` (daemon, `.rc` in the same folder) switches USB Wi-Fi dongles out of their
  "driver CD" mode (#418): a Realtek RTL8821CU first shows up as a mass-storage disk (`0bda:1a2b`, and `0bda:a192`
  for RTL8852BU/CU) that the kernel ignores on purpose, and needs one SCSI eject (usb_modeswitch's `StandardEject`)
  to become the Wi-Fi adapter. It ejects the dongles already plugged in at boot and every one plugged later (uevents).
  The ids are the table at the top of `pc_usb_modeswitch.c`. `pc-usb-modeswitch /dev/bus/usb/BBB/DDD` ejects one device.
- **Broadcom Wi-Fi**: every family Linux can drive is in the image, each PCI id with exactly one driver. `brcmfmac`
  (PCIe, SDIO, USB; the firmware, NVRAM and CLM files of `brcm/` and `cypress/` come from linux-firmware),
  `brcmsmac` (BCM4313, 43224, 43225), `b43` (BCM4306, 4318 with the open OpenFWWF firmware, and 802.11n cards
  such as the BCM43222, whose firmware the PC downloads, see below) and `b43legacy` (older cards) are in-tree
  modules. Broadcom's `wl` (broadcom-sta) is built out of tree by
  `kernel/build_wl.sh` for the cards nothing else runs: the 802.11ac BCM4352 (`14e4:43b1`, Dell DW1550) and
  BCM4360 (`14e4:43a0`, MacBooks), BCM4331, BCM43142, and the ssb BCM4311, BCM4312, BCM4321 and BCM4322, whose
  b43 firmware cannot be shipped. `wl` also drives the BCM43228 (`14e4:4359`, Dell Latitude E6430) and its
  2.4 GHz version BCM43227 (`14e4:4358`) since #532: brcmsmac does not support them, and `b43` runs their N-PHY
  (revision 16, radio 2057 revision 9) only as 802.11g (b43 has no 802.11n), without the PHY's periodic
  calibration, which left the E6430 at 1 to 12 Mbps with beacon losses at -50 dBm. 802.11n does not allow
  TKIP, so an access point that offers only WPA with TKIP gets 802.11g rates (54 Mbps) with any card (mac80211
  logs `WEP/TKIP use, limiting to legacy`); WPA2 with AES on the router is the fix. `wl` runs in its cfg80211
  mode, names its interface `wlan0`, and lists only its own PCI ids; `kernel/patches/0011-*` takes those ids away from the `bcma` and `ssb` bridges, which
  otherwise bind the card and leave it without a driver (#99). `wl` reports its scan results without the time
  it saw them, and Android drops results with no time as older than the scan: `kernel/patches/0015-*` makes
  cfg80211 stamp them when they arrive (#99). The tarball is downloaded from Broadcom and
  checked against its SHA-512 (it is never stored in git), and patched with `external/broadcom-wl`. Not shipped:
  b43's own firmware (Broadcom's license does not let it be redistributed; the PC downloads it, below), Apple's firmware for the T2 parts
  (BCM4377, 4378, 4387). The NVRAM files named after an x86 board's DMI vendor and product usually have spaces
  (`brcmfmac4356-pcie.Xiaomi Inc-Mipad2.txt`), which Android's build cannot copy: `kernel/stage_firmware.sh` renames
  them with an underscore for each space and `kernel/patches/0063` makes brcmfmac ask for that spelling, so the eight
  x86 NVRAMs of linux-firmware (Xiaomi Mi Pad 2, Asus TF103CE and ME176C, Minix Neo Z83-4, Radxa Rock Pi X, Onda V80
  Plus and Intel's Cherry Trail and Bay Trail reference boards) are in the image (#579: the Mi Pad 2's BCM4356 stopped
  answering, `Retrieving cur_etheraddr failed, -5`). brcmfmac loads its vendor part (`brcmfmac-wcc`, `-cyw`, `-bca`)
  by name when the chip's firmware is up, which fails during the coldboot (`mod=wcc: failed -2`): a soft dependency in
  `kernel/modules.options` loads the three right after brcmfmac, and `rootdir/pc-drivers.sh` still probes again a
  chip that gave up. The Mobile Demand Flex10A (BCM43455 on SDIO, Cherry Trail) has an NVRAM and a Bluetooth patch of its own, named
  after it: `wifi/firmware/brcmfmac43455-sdio.mobiledemand-flex10a.txt` (the Minix Neo Z83-4 NVRAM, 37.4 MHz crystal,
  no fixed MAC) and `bluetooth/firmware/BCM4345C0.mobiledemand-flex10a.hcd` (Cypress license in the same folder,
  installed in `/vendor/etc/licenses/cypress-bt/`). `kernel/patches/0040` (brcmfmac DMI quirk) and `0041` (btbcm
  board name from the DMI) make the two drivers ask for those names, and only on that board: other BCM43455 and
  BCM4345C0 machines keep their own NVRAM (EFI or a file) and patch. Without the NVRAM brcmfmac stops with
  `HT Avail timeout` and there is no `wlan0` (#294). The first Flex10 (BCM43241B4 on SDIO, Bay Trail) has no NVRAM
  either, not even in EFI, and its DMI strings (`To be filled by O.E.M.`, board `Aptio CRB`) give a name with spaces:
  `kernel/patches/0060` points it, by those strings plus BIOS `5.6.5` of `03/28/2014`, at linux-firmware's
  `brcmfmac43241b4-sdio.Advantech-MICA-071.txt` (same chip, 37.4 MHz crystal), so nothing of its own is shipped (#407).

**b43 firmware (#367).** `b43` drives the 802.11n Broadcom cards that stay on the `bcma` and `ssb` bridges, such as
the BCM43222 (`14e4:4350`, N-PHY; the BCM43228 of the Dell Latitude E6430 that #367 was about is `wl`'s since
#532, above), but runs them with Broadcom's
microcode, which cannot be shipped; the image only has OpenFWWF, which covers the 802.11g cores of revisions 5 to
10. As the FaceTime HD camera and the Bluetooth patches, the PC fetches it itself, the way Debian's and Ubuntu's
`firmware-b43-installer` do: `rootdir/pc-b43-firmware.sh` downloads
`broadcom-wl-6.30.163.46.tar.bz2` from the URL Debian uses (b43-fwcutter `1:019-14`,
`github.com/minios-linux/b43-firmware`, 7.3 MB), checks Debian's SHA-512
(`0144894fbbb5e8eb...710311ae9`, in full in the script), unpacks `broadcom-wl-6.30.163.46.wl_apsta.o` (sha256
`61b087871ee28e748f709ee6d39106d8a0b928aa2de2d7cb4b96427433bd0349`) with `bzcat` and `tar`, and cuts the 155
`.fw` files out of it as b43-fwcutter 019 does, with b43-fwcutter's own table of offsets and lengths for that file
and `xxd`, `awk` and `printf` (the format is small: an 8-byte header, microcode with its 32-bit words byte-swapped,
initial values rewritten from 8-byte records to 4 or 6 bytes). No new binary is needed. The result must match the
real tool byte for byte: the sha256 of the file list's `sha256sum` is pinned
(`75e79f0d105038f343e35f665cf050443f1ab916bfc0937f119117068560ed50`), and a mismatch installs nothing. The files are
kept in `/metadata/pc-firmware/b43` and the folder is bound over `/vendor/firmware/b43`. `b43` is kept out of
ueventd (`kernel/modules.blocklist`), because it asks for its firmware while it probes: the same script, at post-fs,
binds the folder when it is complete and then loads `b43`, so on later boots the card comes up at boot. The
download runs once the system is up (`boot_completed`), only when a core on the `bcma` or `ssb` bus matches one of
b43's own aliases (`modules.alias`), has revision 11 or newer and is not taken by another driver (`brcmsmac` matches
some of the same cores); it waits for an unmetered network (Ethernet or a phone's USB tethering, since the card
itself is the Wi-Fi), with 7 tries as above. After the first download `b43` is unloaded and loaded again so the card
comes up without a reboot. Nothing happens when the firmware is already there. `persist.vendor.pc.b43fw.download=0`
turns the download off; log: `logcat -s pc-b43-firmware`. `b43legacy` cards (core revisions 2 and 4) need the older
3.130.20.0 firmware and are not covered.

**License of `wl`**: Broadcom's Software License Agreement (`lib/LICENSE.txt` in the tarball, shipped as
`/vendor/etc/licenses/broadcom-wl/LICENSE.txt`) lets anyone distribute the software "complete, unmodified and
only for use with a Broadcom Product", under that agreement and with a copy of it, and makes the distributor
defend and indemnify Broadcom against third-party claims. The module is proprietary (`MIXED/Proprietary`
taints the kernel); the wrapper around it only carries open patches.

- **Wi-Fi power saving**: Settings > Network & internet > Internet > Network preferences has a Wi-Fi power saving
  switch, on by default (`Settings.Global pc_wifi_power_save`, unset or 1 = on, 0 = off). Off keeps the adapter out of
  power save on every path (connect, DHCP, Wi-Fi locks): `ClientModeImpl.setPowerSave` in packages/modules/Wifi sends
  power save off while the key is 0, and the change applies at once. It is for streams, games and calls that lag on
  drivers whose power save adds latency, such as `wl` on a MacBook Air, where a stream inside a browser web app never
  gets the low-latency Wi-Fi lock (#325).

</details>

## Bluetooth

- **Profiles:** A2DP source, AVRCP, HFP, HID host, GATT, OPP, PAN, plus LE Audio & hearing aids (auto-disabled on controllers without CIS Central support) and legacy Bluetooth 2.1/3.0 Classic controllers.
- **On-device firmware downloads:** non-redistributable firmware for supported Broadcom `.hcd` controllers (MateBook HZ-W19, HP 250 G4, Xiaomi Mi Pad 2) and **MediaTek MT7927** downloads automatically on an unmetered network with SHA-256 verification (disable via `persist.vendor.pc.btfw.download=0`).
- Includes fixes for CSR8510 clones, Surface Go QCA6174 crashes and missing QCA6174 Bluetooth addresses.

<details>
<summary>Full Bluetooth controller quirks, Broadcom <code>.hcd</code> & MediaTek MT7927 firmware details</summary>

- **Bluetooth**: the stack starts the profiles a PC needs (A2DP source, AVRCP, HFP, HID host, GATT, OPP, PAN).
  Controllers without Low Energy work, and the default HAL no longer spins on short rfkill
  reads.
  LE Audio and hearing aids are on, with Googlebook's profiles: BAP unicast client, CSIP, VCP, HAP, ASHA,
  BAS (battery of LE headsets) and the MCP and CCP servers (`device.mk`). The stack keeps the LE Audio
  profiles off by itself when the controller does not report Connected Isochronous Stream (Central)
  support, so older controllers stay on A2DP and HFP; `dumpsys bluetooth_manager` shows
  `isLeConnectedIsochronousStreamCentralSupported`. Expected to do LE Audio (not tested here): Intel
  AX210, AX211, AX411 and BE200/BE201/BE202, Realtek RTL8852BE, RTL8852CE and RTL8922AE, Qualcomm
  WCN6855/WCN785x, MediaTek MT7925 (and MT7927 once its firmware is installed); they report CIS with
  current linux-firmware. Depends on the firmware: Intel AX200/AX201 and MediaTek MT7921/MT7922. Not expected:
  Intel 7260/8260/9260/9560, Qualcomm QCA6174/QCA9377,
  Atheros, Broadcom, CSR and other Bluetooth 4.x/5.0/5.1 controllers. The audio uses the software path of
  the Bluetooth audio HAL (LC3 in the stack, no offload). Each device's details in Settings have an
  "LE Audio" switch to go back to A2DP and HFP for that device. Broadcast (Auracast) stays off.
  Bluetooth in suspend as on Googlebook is opt-in: `setprop persist.sys.pc.bt.suspend 1` (root), then
  turn Bluetooth off and on. When the screen turns off or the lid closes the stack then disconnects
  every device, stops scanning and advertising and lets only keyboards and mice wake the PC
  (`bluetooth/pc-bt-suspend.rc` sets the `bluetooth.power.suspend.*` properties; the
  `adapter_suspend_mgmt` flag comes from `vendor/pc/ui`). It is off by default because a Bluetooth
  mouse or headphones disconnect at every screen off.
  **Bluetooth speaker** (opt-in, off at every start): the Sound panel (PcSound) has a "Bluetooth speaker"
  switch, and quick settings a "Bluetooth speaker" tile. Turned on, Bluetooth restarts with A2DP sink and
  AVRCP controller in place of A2DP source and AVRCP target, the PC shows as a loudspeaker (class of device
  36,4,20) and stays visible for 5 minutes. A phone, tablet or laptop (Android, iPhone, Windows, macOS, Linux)
  pairs with it from its own Bluetooth settings and plays through the PC's output; a notification shows
  "Playing from <device>" with the track title and previous, play or pause and next. Headphones and speakers
  paired to the PC do not play while the mode is on and come back when it is turned off (Bluetooth restarts
  again). AOSP 17 can run source and sink together (both properties true), but a device that is both (a
  Linux laptop with PipeWire, another PC) could then connect in either direction, so the mode swaps the role.
  `bluetooth/pc-bt-speaker.rc` sets the `bluetooth.profile.*` properties on `sys.pc.bt.speaker`. Calls
  (HFP hands-free) are not part of it.
  On the legacy Intel ROM (Wireless 7260, USB 8087:07dc) the discovery LE scan runs at half the duty cycle:
  at 100% the controller never ran the Classic inquiry, which ended after 12.8 s with no result while LE
  devices showed ([#167](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/167), confirmed there:
  devices show after the update; `patches/packages/modules/Bluetooth/0003`).
  The stack asks for LE Read Buffer Size V2 only when the controller has an ISO feature (CIS, ISO broadcaster
  or synchronized receiver), as Linux does; otherwise it reads V1. An Intel Wireless-AC 9560 (USB 8087:0aaa,
  no ISO) lists V2 among its commands but refuses it, and the Bluetooth process crashed at every start and
  stayed off. A V2 answer that still fails now falls back to V1 instead of aborting
  ([#464](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/464), confirmed on 20261220-1618;
  `patches/packages/modules/Bluetooth/0006`).
  Dongles sold as the CSR8510 (USB 0a12:0001) that are clones list commands they never answer, and after
  one of them they answer nothing, not even a Reset, until they are unplugged. Linux spots them and works
  around those commands, but the HAL uses an HCI user channel, which skips that, so the stack crashed on
  Read Default Erroneous Data Reporting at every start. The stack now spots the clones the same way and
  treats those commands as unsupported (`patches/packages/modules/Bluetooth/0007`). `kernel/patches-on-surface/0007`
  lets the kernel's suspend cycle for these clones (without it their ACL data never arrives) also work
  when the dongle is plugged in while the PC runs
  ([#513](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/513), confirmed with a test patch on
  20261224-0800).
  A Command Complete or Command Status for an opcode other than the command in flight is logged and dropped,
  as Linux does: the Qualcomm QCA6174 of the Surface Go (USB 0cf3:e302) answers LE Set Random Address twice,
  and the second answer, arriving while Write Extended Inquiry Response was in flight, aborted the Bluetooth
  process at every start, so Bluetooth turned itself off and on in a loop
  ([#556](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/556), not confirmed yet;
  `patches/packages/modules/Bluetooth/0009`, next to `0004` for a response with no command in flight).

- **QCA6174 Bluetooth address**: a QCA6174 whose NVM holds no address (Galaxy Book 12) answers `00:00:00:00:5A:AD`,
  the same on every such PC, and devices paired to it dropped and could not reconnect.
  `kernel/patches-on-surface/0002` (applied after the Surface series, which also changes `btusb.c`) gives it an
  address hashed from the PC's DMI identity (stable, different from PC to PC, locally administered; random
  without a DMI identity) with the controller's own address command, only when the controller reports that default
  one, at every open.

**Broadcom Bluetooth patches** (`.hcd`): a Broadcom combo chip with no patch in `/vendor/firmware/brcm` works as
Low Energy only (classic scan finds nothing). linux-firmware has only `BCM-0a5c-6410.hcd`. The MateBook HZ-W19's
BCM4356A2 (USB `0a5c:6420`, #322) needs `BCM4356A2-0a5c-6420.hcd` (build 0293). Broadcom's WIDCOMM license lets the
file be used only with Broadcom products and does not allow redistribution, so it is not in the image or in any repo:
the PC downloads it itself, as it does Apple's camera firmware. `rootdir/pc-bt-firmware.sh` has a table (USB id, path,
URL, sha256); the entries come from [winterheart/broadcom-bt-firmware](https://github.com/winterheart/broadcom-bt-firmware)
at commit `f326999656515a0749258dfefb7cc6731e9933d5`: this one is 41531 bytes, sha256
`1de8298472cc7fa7b794b51fb639d309bbcaf0082c6fa1fea3fa62713098f65a`. The HP 250 G4's BCM43142A0 (USB `0a5c:216d`,
#516) takes `BCM43142A0-0a5c-216d.hcd` (build 0329, 29618 bytes, sha256
`9ac1e0fac850eec21cda47977858039ffc774d0cfffc6688093a722efc5a3ec0`). On its ROM code the kernel times out on Read
Local Supported Features (`Opcode 0x1003 failed: -110`), hci0 never leaves its setup, the HAL keeps waiting for it and
the Bluetooth switch stays greyed out. When the controller is on the USB bus and the system
is up (`boot_completed`), the script waits for a network that is not metered (validated, or with partial connectivity:
Android's check reaches Google over HTTPS, which China blocks), downloads the file (7 tries, 30 s doubling
up to 10 min; a file on `raw.githubusercontent.com`, blocked in China, is fetched from jsDelivr's mirror of the same
commit, `cdn.jsdelivr.net/gh/OWNER/REPO@COMMIT/PATH`, when GitHub fails, #579; each failure is logged with its URL and
curl's error), checks the sha256 (a mismatch installs nothing and is logged) and keeps it in
`/metadata/pc-firmware/btfw`. The kernel only looks in the read-only `/vendor/firmware`, so the image carries an empty
placeholder `brcm/BCM4356A2-0a5c-6420.hcd` and the file is bound over it (at post-fs on later boots). After the first
download the controller is re-enumerated once (`authorized` 0 then 1) so btusb loads the patch without a reboot; a
marker in `/dev` allows one re-enumeration per boot. `persist.vendor.pc.btfw.download=0` turns the download off; log:
`logcat -s pc-bt-firmware`. Another PID's patch must not stand in for it: the 13d3:3485 one hangs this controller.
A controller on a UART (`hci_uart_bcm`, tablets) has no id, the kernel asks for the chip's plain name and the patch is
the board's (crystal, wiring), so its line names the board as brcmfmac does, `dmi:` plus DMI vendor-product with an
underscore for each space, and the controller is bound again to `hci_uart_bcm` instead of re-enumerated. The Xiaomi Mi
Pad 2's BCM4356A2 (#579) takes `BCM4356A2.hcd` ("BCM4356 37.4MHz Xiaomi A3-0084", 64031 bytes, sha256
`a0043d2b08feca9541c72ddff7a14bd4a8811151aa0a1a19df575019cf608ca6`) from
[xiaomi-latte-dev/docs](https://github.com/xiaomi-latte-dev/docs) at commit
`c0c672d128e4e0dac497b4af7b40fea64df6ec19`. Its placeholder `brcm/BCM4356A2.hcd` stays empty on every other PC, and
the kernel refuses an empty file as it does a missing one.
**MediaTek MT7927 Bluetooth** (MT6639 on USB, #665: ASUS ROG Crosshair X870E Glacial, `0489:e13a`): the kernel drives
it (btusb and btmtk) and linux-firmware has the chip's Wi-Fi files, but not `mediatek/mt7927/BT_RAM_CODE_MT6639_2_1_hdr.bin`,
which MediaTek has not released for redistribution (linux-firmware MR !946 was closed for that). Without it btmtk
cannot set the controller up and the Bluetooth switch stays off. Its table lines (the six USB ids btmtk lists for
MT6639) take it out of ASUS's own Windows driver: the script downloads
`DRV_WiFi_MTK_MT7925_27_TP_W11_64_V5706054_20260706R.zip` (24 MB, into `/data/local/tmp`, removed afterwards) from
`dlcdnets.asus.com`, takes the 571349 bytes at offset 500236 of its `mtkwlan.dat` (build 20260611041233, sha256
`2135f2c4220cfa6e8eb9fdf430517098c13b862a95844bbff0153240a768efa8`), and binds it like the Broadcom patches. ASUS's
ZIP ends with 256 bytes after the end record of its central directory (a signature), and Android's `unzip`
(libziparchive) refuses such an archive ("Invalid file") and writes nothing, so 20261228-1403 only logged "checksum
does not match" on every try. The script now cuts an archive back to the end of that record before it unzips it, and
logs unzip's message when the member does not come out whole. A line
with a fifth column `zip:MEMBER:OFFSET:LENGTH` works that way; the first two columns are the id and the path under
`/vendor/firmware`. `device.mk` adds its placeholder only while the linux-firmware tree has no such file, and the
script skips a line whose file in the image is not empty. Kernel patch `0109` stops btmtk from resetting the
controller after a firmware that is missing: it reset it about twice a second without end (`reset high-speed USB
device` in the kernel log), and a few hundred resets can leave the chip silent until the PC loses standby power.
A new entry means a new line in the table and a new placeholder in `device.mk`.

</details>

## Mobile data and GPS

Built-in laptop LTE/5G & GNSS modems (Qualcomm X20/X55, Dell DW5820e/DW5829e, Foxconn T77W968, Sierra EM7xxx, Quectel EM12, Surface Go/Go 2 X16) are managed by `pc-modemd`.

- Configure in **Settings > Network & internet > Mobile data** (shown automatically when a modem is detected; supports custom APN, auth, IPv4/IPv6).
- Run `adb shell pc-modemd --probe` or `--report` for diagnostics.

<details>
<summary>Technical details (<code>pc-modemd</code>, MBIM/QMI GNSS strategies & modem quirks)</summary>

- **Mobile data and GPS** (`modem/`): the LTE/GNSS modem built into many business laptops (Dell DW5829e and
  DW5820e, Lenovo, HP and Foxconn T77W968 and the other Qualcomm X20/X55 modules, Sierra EM7xxx, Quectel EM12).
  One root daemon, `pc-modemd`, owns the modem, because two processes on `/dev/cdc-wdmN` would fight over MBIM
  transactions. It finds the modem in sysfs (a USB device with a `cdc_mbim` or `qmi_wwan` interface, its
  `cdc-wdmN`, `wwanN` and serial ports, or the kernel's `wwan` class), and then:
  - **Data**: our own MBIM client (no libmbim) opens the device, reads its capabilities, checks the SIM (no SIM or
    a PIN-locked one only shows in Settings, quietly), turns the radio on, registers, attaches, connects with the
    access point (`modem/daemon/AccessPoint.cpp`: the APN set in Settings, or an empty one first, so the modem and
    the SIM choose, then the APNs provisioned on the SIM; with the user name, password, authentication and IP type
    set in Settings, each authentication and IP type tried in turn), reads the IP
    configuration and puts the addresses and MTU on `wwan0` (rtnetlink). It reconnects when the network drops.
    `PcModem` (a system app) registers a `NetworkAgent` for `wwan0`, so Android gets a metered cellular network with
    routes, DNS and validation. A NetworkAgent was picked over Ethernet because `EthernetTracker` runs DHCP on the
    interface (the modem has none) and cannot take an address that changes at every connection.
    Only MBIM modems get data; a `qmi_wwan` modem gets GPS only.
  - **GPS**: `android.hardware.gnss-service.pc` (AIDL `android.hardware.gnss` V7, minimal: start and stop, a
    location from RMC and GGA, satellites from GSV and GSA, the NMEA callback; the extensions report unsupported)
    asks the daemon for the engine over `/dev/socket/pc_modemd` and reads NMEA back. The daemon tries these ways to
    start the engine in order until NMEA arrives (`modem/daemon/Gps.cpp`, `kStrategies`), logging each attempt:
    QMI LOC over MBIM (NMEA reports; the sentences come as QMI indications and usually on the NMEA port as well;
    first, because a Qualcomm modem's NMEA port streams empty sentences while its engine is off), a serial port
    that already streams NMEA, AT commands for Quectel (`AT+QGPS=1`), Sierra (`$GPS_START` written to
    the NMEA port), Fibocom, Telit, SIMCom, u-blox, and the `AT$GPS=1` and `AT+GPS=1` variants.
  - **Settings**: Network & internet > Mobile data: the switch (`persist.sys.pc.modem.enabled`), the access point,
    the modem's state and the GPS state. The entry shows only where the daemon found a modem. The access point
    dialog has the fields of Android's APN editor that an MBIM session uses, one property each, all empty for
    automatic: APN (`persist.sys.pc.modem.apn`), user name and password (`apn_user`, `apn_password`),
    authentication (`apn_auth`: `none`, `pap`, `chap`, `pap_chap`; automatic is PAP or CHAP with a user name, none
    without), MCC and MNC (`apn_mcc`, `apn_mnc`: the access point is used only with a SIM whose IMSI starts with
    them), APN type (`apn_type`: used for mobile data when empty or with `default` or `*`, as on Android), protocol
    and roaming protocol (`apn_protocol`, `apn_roaming_protocol`: `ipv4`, `ipv6`, `ipv4v6`; automatic is IPv4v6
    and then IPv4; the roaming one applies while the modem is registered on another network). An access point for
    another carrier or without `default` is left out and the automatic one is used, which the log says. Proxy and
    MMS fields are not there: the daemon carries no MMS. A session that the network accepts but gives no address
    goes on to the next attempt.
  - **Diagnostics**: everything the daemon tries and gets goes to logcat with the tag `pc-modemd` (the GNSS HAL
    uses `pc-gnss`, the app `PcModem`), so the Diagnostics app's log zip shows where it stopped.
    `adb shell pc-modemd --probe` prints the same report (device capabilities, SIM, radio and registration state,
    the IP configuration, each GPS strategy and its result, the first NMEA lines); it runs a GPS test of up to
    100 seconds. `pc-modemd --report` prints the log kept since the daemon started, without the test.
    The kernel side (`cdc_mbim`, `qmi_wwan`, `option`, `qcserial`, `wwan`, `cdc-wdm`) is already built as modules.
  - **Quirks** (`modem/daemon/ModemQuirks.cpp`, chosen by the modem's USB id and driver, before each MBIM open):
    the Surface Go and Go 2 LTE modem (Qualcomm Snapdragon X16, USB `045e:096e` on the Go, `045e:09a5` on the Go 2, `cdc_mbim`) does not take the NTB input
    size cdc_ncm sends while it binds, and answers every MBIM open with a failure. The daemon writes `rx_max` under
    `/sys/class/net/wwan0/cdc_ncm/` (16383, then 16384, so cdc_ncm sends the size again), as linux-surface's wiki
    does at boot before ModemManager starts; the reporter's test of the same writes opened the modem (#238).

</details>

## Cameras

| Camera Type | Support Summary |
|---|---|
| **USB webcams** | Works out of the box via External Camera HAL (480p/720p/1080p video profiles, portrait-panel orientation support) |
| **Intel IPU6** | `libcamera` simple pipeline + software ISP (Surface Go 4 working; Surface Pro 9 supported) |
| **Intel IPU3** | `libcamera` IPU3 pipeline + ImgU ISP (Surface Go 1–3, Surface Pro 6, Huawei MateBook HZ-W19, Dell Latitude 5175/5290 2-in-1) |
| **MacBook FaceTime HD (`14e4:1570`)** | 2012–2017 MacBooks: open **Diagnostics > Camera > Download firmware** to fetch Apple's firmware on-device (~18 MB, kept across updates) |

<details>
<summary>Full USB webcam, Intel IPU6, Intel IPU3, FaceTime HD & orientation details</summary>

- **Camera**: USB webcams through the external camera HAL; minigbm aligns NV12 and YV12 strides, and the
  camera HAL's SELinux policy finds the gralloc allocator and mapper. `camera/media_profiles_V1_0.xml` gives
  webcams 100 to 107 a 640x480 recording profile at 30 fps (H.264 and AAC), which a camera app's video mode
  needs; CameraX builds 720p and 1080p from it on a webcam that has those sizes. The webcam HAL also lists
  each frame rate as a fixed range (our `hardware/interfaces`): CameraX apps such as Aperture only
  offer video at a fixed rate, and crashed in video mode without one (#72).
  A laptop's built-in webcam (`removable` = `fixed` on its USB device) reports the front camera, a plug-in one
  the external camera; both keep the HAL's IDs from 100. Aperture took only cameras 0 and 1 as main cameras and
  left the built-in webcam out as an auxiliary camera, so it found no camera while other apps used it (#520):
  `patches/packages/apps/Aperture/0002` makes the camera with the lowest ID of each facing a main camera too.
  The HAL locks the frames it fills with `CPU_WRITE_OFTEN` only (our `hardware/interfaces`): with the
  consumer's `CPU_READ_OFTEN` in the lock, gralloc read every frame in through a GPU copy on AMD and copied it
  back at unlock, 30 times a second (#351).
  A webcam that does not stream 640x480 or 320x240 (only 16:9 sizes, a Dell Chromebook 11 3189's) still lists them:
  the HAL crops and scales them from its smallest larger size. CameraX asked for the profile's 640x480 and the
  configuration failed, so Aperture closed in video mode. The HAL also waits up to 3 s, as cameraservice does, for
  the buffer of each request, and gives back a buffer that comes after it gave up: one kept buffer left the preview
  stream unable to drain, and switching to video closed the camera (#548, both in the `hardware/interfaces` fork).
- **Cameras behind an Intel IPU6** (Surface Pro 9, #130, and Surface Go 4, #558; both Surface Go 4 cameras give a
  picture on 20261225-1604, the Surface Pro 9 has not tried the camera HAL yet): [libcamera](https://libcamera.org/)
  (LGPL-2.1+, upstream v0.8.0 at `external/libcamera-upstream`; AOSP's `external/libcamera` is ChromeOS' older copy
  without the software ISP) is built by aospext with its simple pipeline, software ISP and Android camera HAL
  (`camera.libcamera`), which LineageOS' AIDL provider for camera HAL modules loads (`ro.hardware.camera=libcamera`,
  `ICameraProvider/internal/0`). Our changes are patches in `camera/libcamera/patches`, applied to aospext's copy:
  the IPU6 takes unpacked 10-bit Bayer (`bayer_packing: unpacked` in `camera/libcamera/configuration.yaml`; packed
  overflows the CSI-2 FIFO), stray high bits of unpacked samples are cleared, the HAL reports only the rotation
  libcamera leaves (the front OV5693 flips in the sensor, the rear OV13858 has no flips and reports 180), an `aosp`
  platform allocates and maps buffers through libui's gralloc, every Android stream (preview, YUV, JPEG) is made in
  software from the software ISP's RGB (or a greyscale sensor's R8/R10), and cameras load without a
  `camera_hal.yaml` entry. libcamera logs to logcat (tag `android.hardware.camera.provider-service.lineage`, from
  `camera/libcamera/patches/0007`): warnings and errors from everything, information from the HAL, the camera
  manager, the IPA manager and proxy, and the IPU3 pipeline and IPA; `setenv LIBCAMERA_LOG_LEVELS` or
  `LIBCAMERA_LOG_FILE` on the service still win. `kernel/patches/0031` reports the OV13858 upside down and starts the OV5693 with both
  flips on. Software ISP tuning: `camera/libcamera/ipa/softisp`. `libcamera-cam` (libcamera's `cam`) is in
  `/vendor/bin` for tests from a root shell with `stop vendor.camera.provider`. Building it needs python3 with
  jinja2, ply and yaml, and openssl, on the build machine.
  The simple pipeline fills in a buffer count of 0 (what the HAL asks for) without reporting the configuration as
  adjusted (`camera/libcamera/patches/0015`): the HAL refuses an adjusted configuration, so both IPU6 cameras of a
  Surface Go 4 opened and then failed to configure their streams (#558; both give a picture on 20261225-1604).
  The software ISP's white balance starts each configuration from the camera's last estimate
  (`camera/libcamera/patches/0017`): libipa started it from unity gains, the sensor's raw green, as our tuning files
  have no colour gains curve, and the gains move a fifth of the way per frame, so every open of the camera and every
  reconfiguration (a video call changing resolution) flashed green for about half a second (#558).
  On such a camera all the Android streams come from one RGB libcamera stream, and they share its buffers
  (`camera/libcamera/patches/0018`): a mapped stream used to allocate its own the first time a request left out the
  first stream, which libcamera refuses once the camera runs, so every photo (a still capture with only the JPEG
  stream) crashed the camera provider in `Request::addBuffer` (#558). A request now waits up to a second for a free
  buffer, fails instead of crashing when none comes, and a failed request gives its buffers back.
  Closing such a camera no longer hangs for 5 seconds (#558): the requests that were still being captured or
  converted when it stopped came back as successful frames without a timestamp, which the camera service keeps in
  flight until `waitUntilDrained` times out. They now complete as cancelled
  (`camera/libcamera/patches/0019`), and the HAL fails any request that still has no sensor timestamp
  (`camera/libcamera/patches/0020`). The focus motor of the Surface Go 4's rear OV8865 (DW9714) gets its
  `/dev/v4l-subdev` node (`kernel/patches/0105`): the IR camera's OV7251 fails to probe there, so the ISYS notifier
  never completes, and a lens that binds after the sensors got no node. The simple pipeline has no autofocus
  algorithm yet, so the lens stays at its rest position.
  The OV5693 and OV8865 drivers cleared the sensor's mirror bits for an unflipped picture, which comes out mirrored:
  both Surface Go 4 cameras (rotation 0 in their SSDB and _PLD) gave mirrored photos, and the rear camera's picture
  turned upside down when the tablet was held in portrait (#558). `kernel/patches/0110` sets those bits for an
  unflipped picture and clears them for a horizontal flip, as the ov5675 and ov8856 drivers do, which also takes
  the mirror out of a sensor mounted upside down, which libcamera flips both ways (the Surface Pro 9's OV5693).
  The OV5693 driver also ended its crop window one column and one row past the crop rectangle, so a mirrored or
  flipped readout started one pixel off: the front camera's colours went wrong with the mirror on, and its binned
  mode (video calls up to 1280x720) stopped streaming (#558). `kernel/patches/0118` ends the window on its last
  column and row, as OmniVision's register tables do, and the Bayer order stays BGGR with any flip.
- **Cameras behind an Intel IPU3** (Surface Go 1 to 3 and other Skylake to Amber Lake PCs; pictures reported
  on the Surface Go 1, #426, the Surface Pro 6, #466, the Huawei MateBook HZ-W19, #483, and the Dell Latitude 5290
  2-in-1, #517): the
  same libcamera build has the `ipu3` pipeline handler (CIO2 receiver and ImgU ISP, with the ImgU firmware
  `intel/ipu3-fw.bin`) and its IPA, which has no tuning for these sensors and takes `ipa/ipu3/uncalibrated.yaml`.
  The ImgU gives NV12 itself, so no software ISP. `camera/libcamera/configuration.yaml` lists `ipu3` in
  `pipelines_match_list`. `kernel/build_kernel.sh` takes four patches of linux-surface's `cameras` set (the rest of
  it stays out): the TPS68470 PMIC passes I2C on to the devices wired behind it (daisy chain), the rear camera's
  focus motor (DW9719) waits for its supply before it is probed (a focus motor that never probes keeps the CIO2
  from registering any camera), and the OV8865 programs its mode when the stream starts, since the focus motor
  keeps it powered. The IPU3 IPA's autofocus follows `AfMode` (`camera/libcamera/patches/0008`): manual is the
  default and what Android's AF off gets, so the lens stays put (at 1 m, or at `LensPosition`); auto scans once per
  `AfTrigger`; continuous keeps scanning as before. The HAL still reports only AF off. `LensPosition` maps linearly
  onto the 1024 VCM steps (0 is infinity, the last step 10 cm) until lenses get a calibration.
  The NV12 buffer the HAL adds for a JPEG stream is allocated with camera write (`camera/libcamera/patches/0010`),
  so gralloc gives it the ImgU's 64 byte line pitch instead of the GPU's 256 (photos at 1920 or 1600 wide had a
  green band at the bottom, #460), and the JPEG encoder reads lines of the stream's stride. The ImgU has two
  YUV outputs (main and viewfinder): when Android asks for more YUV sizes than that, as a camera app's photo mode
  with a preview, a YUV stream and a JPEG stream does, the HAL makes the smallest YUV stream from a larger NV12
  one in software, centre cropped to its aspect ratio and scaled (`0011`, #466).
  The GalaxyCore GC5024 front camera of the Huawei MateBook HZ-W19 and MateBook E (#483, works on the HZ-W19 on
  20261221-1630) comes from
  [neariot's huawei-matebook-e-camera](https://github.com/neariot/huawei-matebook-e-camera) (GPL-2.0): its sensor
  driver (`kernel/patches/0074`, `CONFIG_VIDEO_GC5024` in `pc.config`), ipu-bridge's `GCTI5024` entry (`0075`)
  and the TPS68470 board data of both models (`0076`; the HZ-W19's matches any INT3472 instance). It streams the
  1920x1080 crop at 30 fps (`options gc5024 mode_1080p=1` in `kernel/modules.options`): the full 2592x1944 mode is
  below 30 fps, and libcamera's HAL drops such YUV streams. `camera/libcamera/patches/0009` gives libcamera its
  sensor helper and properties (the IPU3 IPA refuses a sensor without a helper) and lets a sensor without test
  patterns turn them off. It takes `uncalibrated.yaml`. The IPU3 IPA subtracted a black level of 64 on every sensor,
  which tinted the GC5024's picture green (#483, #466): `camera/libcamera/patches/0012` makes it use the sensor
  helper's black level (0 for the GC5024, 16 for the OV5693) and keep 64 for a sensor without one. The Surface Pro 6's
  rear OV8865, which has none, still came out green (#466); `camera/libcamera/patches/0013` logs, at info level and
  every 60 frames, the white balance's counted zones, their means and its gains, and the black level once per stream
  (tags `IPU3Awb` and `IPU3Blc` in the camera provider's log), to tell a white balance that never converges from a
  black level that takes too much. A white sheet in daylight came out neutral, and only dim scenes were green:
  libcamera 0.8's IPU3 white balance counted frames with 10 or fewer bright enough zones as valid, ran the grey
  world on zero means and pulled its gains back to 1.0, the sensor's raw green. `camera/libcamera/patches/0014`
  marks those frames invalid, so the last gains stay, as the IPU3 IPA did before it moved to libipa. A dim room
  still came out green on 20261225-1604: every configuration (each time the camera opens, and the camera app's
  reconfiguration for a photo) started again from unity gains, as the uncalibrated tuning file has no colour
  gains curve, and with no zone bright enough they stayed there. `0016` starts each configuration from the
  camera's last estimate, and when fewer than 11 zones reach 16 of 255 runs the grey world on the zones down to
  4 of 255 (logged as "(dim)") before keeping the gains.
  The Dell Latitude 5175 (#510, not tested yet) has a front OmniVision OV5670 (`INT3479`) and a rear OV8858
  (`INT3477`) behind a TPS68470. Its board data (`kernel/patches/0087`) is the Latitude 5285's, from
  [Thierry Chatard's series](https://lkml.iu.edu/2604.3/02094.html) (v6, tested there with both cameras); `0083`
  (the board data names the clock consumers), `0084` (ipu-bridge's `INT3477`, 360 MHz) and `0085` (the ACPI ID
  of ov8858) are his patches, and `0086` makes ov8858 wait for the endpoint ipu-bridge adds. libcamera already has
  the helpers and properties of both sensors; they take `uncalibrated.yaml`.
  The Dell Latitude 5290 2-in-1 (#517, both cameras work on 20261222-1705) has the same module on its PMIC `INT3472:05`. Its board data
  (`0090`) takes the 5175's values plus the VCM supply of the rear DW9714 lens driver (`vcc` of
  `i2c-INT3477:00-VCM`), as [Vitalii Tytskyi's 5290 kernel](https://github.com/vitovt/dell-5290-camera-kernel)
  (tested there with both cameras) does. `0088` is Thierry's quirk for the 5285's I2C4 (`INT3446`), whose MMIO
  the firmware also gives to another device (`-EBUSY`), and `0089` adds the 5290 to it, as that kernel does.
- **FaceTime HD camera (MacBooks)**: the Broadcom 1570 PCIe camera (`14e4:1570`) of 2012 to 2017 MacBooks has no USB
  or UVC side, so it needs [patjak's `facetimehd`](https://github.com/patjak/facetimehd) (GPL-2.0, our fork [mateusseiboth/facetimehd](https://github.com/mateusseiboth/facetimehd)), built out of tree
  by `kernel/build_facetimehd.sh` (the commit is pinned in the script; it compiles unchanged against 7.2) and
  kept out of ueventd (`kernel/modules.blocklist`). The camera's own processor runs Apple's firmware, which
  Apple's license does not let anyone redistribute, so it is not in the image: **Diagnostics > Camera** has a
  **Download firmware** button for the Mac's owner. It starts (`ctl.start`)
  `pc-facetimehd-fw` (`rootdir/pc-facetimehd-firmware.sh`), which fetches only the pieces it needs from Apple's
  macOS Sierra 10.12.6 update with HTTP range requests (about 18 MB: `AppleCameraInterface` for `firmware.bin`
  5.60.0, which every FaceTime HD Mac supports including the 12-inch MacBook, and `AppleCameraAssistant` for the
  eleven sensor calibration files `NNNN_01XX.dat`), checks each against the SHA-256 sums pinned from
  [facetimehd-firmware](https://github.com/patjak/facetimehd-firmware) and keeps them in
  `/metadata/pc-firmware/facetimehd` of the install folder (so updates keep them). `pc-facetimehd.sh` (post-fs, and
  again after the download) binds that folder over the empty `/vendor/firmware/facetimehd`, where the kernel looks,
  loads the module and binds the camera; the driver picks the calibration file by sensor (the files are optional,
  the camera works without them but with less accurate colors). The driver exposes one `/dev/video` node that
  streams YUYV at the sensor's size (1280x720, or 848x588 on the 12-inch MacBook) and no MJPEG, which the external
  camera HAL did not list: our `hardware/interfaces` adds YUYV (converted with `libyuv::YUY2ToI420`; a
  webcam with both keeps MJPEG) and reports a camera on the PCI bus as the front camera, like a built-in USB
  webcam. It works on a MacBook Air 7,2 after the firmware download (#185, see [Tested devices](Tested-Devices)). `pc-facetimehd-firmware.sh` needs `curl` (added to the
  image, HTTPS with Android's CA folder), `sha256sum`, `gzip`, `head` and `tail` from toybox, and `pc-xzcat`
  (`xzcat/`, built on `liblzma` of external/lzma, installed in `/vendor/bin`) because toybox has no `xz` or `xzcat`:
  that missing tool made the first version fail on every Android PC with "Could not download the firmware from Apple"
  (#185), although the script had run fine on a Linux host. Every step and the exact error go to logcat
  (`logcat -s pc-facetimehd-fw`, with curl's exit code and the PC's date). On failure `vendor.pc.facetimehd.state` is
  `failed` and `vendor.pc.facetimehd.reason` says why (`network`, `clock` for certificate errors from a wrong date,
  `apple` for an HTTP error from Apple's server, `damaged` for a bad download or checksum, `storage`, `tools`), and
  Diagnostics shows the matching sentence. The service runs as `root` in init's shell domain while SELinux is
  permissive; it needs its own domain (network, `/metadata`, `/data/local/tmp`, the properties) before enforcing.

- **Webcam orientation**: the external camera HAL reports sensor orientation 0. On a portrait-native panel
  (Chuwi MiniBook X, #142) the image came out turned 90°, so `rootdir/pc-camera.sh` (init.pc.rc, post-fs, DMI match)
  binds `camera/external_camera_config_portrait_panel.xml` (`Orientation degree="90"`) over
  `/vendor/etc/external_camera_config.xml` before the camera HAL starts. Add another model to `is_portrait_panel`.

</details>
