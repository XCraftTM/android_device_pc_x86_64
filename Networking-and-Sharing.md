Network folder sharing (SMB), system-wide ad blocking, WireGuard VPN tunnels, and DLNA/Miracast casting.

**Contents**

- [Sharing folders on the network](#sharing-folders-on-the-network)
- [Ad blocking](#ad-blocking)
- [WireGuard VPN](#wireguard-vpn)
- [Cast receiver](#cast-receiver)

---

## Sharing folders on the network

Off by default. In Files, right-click a folder and choose **Share on the network**, or open **Share folders on the
network** in the sidebar's Network section. Phones, TVs and other computers then open the folder over SMB 2 or 3
(Windows Explorer, macOS Finder, Android file managers, Kodi, VLC): `\\NAME\<share>` or `\\<address>\<share>`, both
shown on the page. Each folder has a name on the network and is open either to the user name and password (read
only, or read and write) or to anyone on the network (read only). The server runs only on wired networks and on
Wi-Fi with a password, and pauses on open Wi-Fi; a notification says what it is doing.

<details>
<summary>Technical details (<code>ksmbd</code>, <code>ksmbd-tools</code> & <code>pc-sharesd</code>)</summary>

How it is built:

- The kernel's SMB3 server, `ksmbd`, built in (`kernel/config.d/smbserver.config`, no Kerberos). It listens on port 445
  only while its user space runs.
- [ksmbd-tools](https://github.com/cifsd-team/ksmbd-tools) (`external/ksmbd-tools`, GPL-2.0), built with GLib by aospext
  into `/vendor/bin/ksmbd.tools`, which acts by the name it is started as. Its configuration lives in
  `/data/misc/pc_smb/ksmbd` (meson `sysconfdir`), its lock in `/mnt/pc_smb` (tmpfs, `rundir`).
- Files' root service `pc-sharesd` (packages/apps/PcFiles/daemon) keeps each user's shares and the account (the NT
  hash only), writes `ksmbd.conf` and `ksmbdpwd.db`, starts `ksmbd.mountd` and stops it with `ksmbd.control -s`, and
  stops the server when that user logs out. The shares are the folders on `/data/media/<user>`, served as `media_rw`
  like the storage service does, so the files the other devices write show in every app at once.
- Files' `SharingService` follows the networks, binds the server to the private ones' interfaces and announces the
  PC: mDNS (`_smb._tcp`) for Android, macOS and Linux, WS-Discovery and LLMNR for Windows (it lists the PC under
  Network and opens `\\NAME`).

Windows 10 and 11 refuse guest access by default: use a folder with a password there. Details, the protocol and the
limits: packages/apps/PcFiles/README.md, "Sharing folders".

</details>

## Ad blocking

Settings > Network & internet > Ad blocking blocks ad and tracker domains in every app, from the block lists you
add by URL (hosts files such as StevenBlack's, plain domain lists), minus your allowed domains, plus your own.
Lists update once a day and with Update now. The system app PcAdBlock downloads and merges them into a hosts
file, and a root init service binds it over `/system/etc/hosts`; the system resolver reads that file before
it asks any DNS server, so it also works with Private DNS on. It does not cover apps with their own DNS over
HTTPS (Chrome's Secure DNS, Firefox), a VPN that resolves names remotely, or per-app rules. The network manager
can add rules for every app in `/data/misc/pc-dnsfilter/app-rules.json`
(`{"version":1,"rules":[{"uid":-1,"domain":"example.com","action":"block"}]}`; rules for a single uid are ignored,
a hosts file cannot tell the apps apart). Details: packages/apps/PcAdBlock/README.md.

## WireGuard VPN

The network manager's VPN page (Network manager > VPN; the tunnel's notification opens it too) keeps WireGuard
tunnels without any app: import a `.conf` file, scan the QR code a VPN provider shows (camera, or an image of the
code), or fill in the keys and peers by hand (Generate makes a private key and shows its public key). The switch
of a tunnel connects it. Nothing runs until a tunnel is added, and a tunnel only connects when switched on.

- Supports per-app inclusion/exclusion, Always-on VPN, and **Block connections without VPN**.

<details>
<summary>Technical details (kernel WireGuard, <code>NetworkAgent</code> & diagnostics)</summary>

- **The tunnel** is the kernel's WireGuard (`wireguard.ko`, `kernel/config.d/wireguard.config`). The system user's
  process of PcNetwork resolves the servers and has `pc-netctl.sh wgup` (root) create `wg0`, set its keys and peers
  with `wg setconf` (`external/wireguard-tools`), its addresses and MTU; the private key file is removed as soon as
  the kernel has it. The tunnel's own UDP packets carry the mark `0xe0000` (netd's protected-from-VPN bit and the
  system permission), so they leave through the default network and never loop into the tunnel.
- **The network**: the app registers `wg0` with the system as a VPN network for the apps of the account that owns
  the tunnel, the way OEM VPNs are registered (`NetworkAgent`, `VpnTransportInfo` type `TYPE_VPN_OEM`), with the
  routes of the peers' allowed IPs, the DNS servers and the MTU; a family the tunnel does not carry is unreachable,
  as with the system's own VPNs. Apps see a normal VPN (the per-app *Block VPN* switch applies to it).
- **Apps**: all apps, only some, or all but some (the file's `IncludedApplications` / `ExcludedApplications`, as
  WireGuard's Android app writes them), chosen in the editor.
- **Always on**: one tunnel connects at boot and whenever the default network comes back, and retries every 30 s
  while it fails. **Block connections without VPN** is the system's own lockdown
  (`ConnectivityManager.setRequireVpnForUids`, what the platform's always-on VPN uses) over the tunnel's apps.
  Disconnecting it by hand, or connecting another tunnel, turns Always on off. One tunnel at a time on the device.
- The system shows its VPN key only for `VpnService` VPNs, so a connected tunnel shows an ongoing notification with
  Disconnect. Settings > Network & internet > VPN does not list these tunnels (a Settings entry that opens the page
  is a proposal for the Settings owner, `org.lineageos.pcnetwork.action.VPN`).
- Files: tunnels in PcNetwork's own storage (`files/wireguard/user-<id>/<name>.conf`, system uid only), the root
  side's files in `/data/misc/pcnet` (`wg.conf`, `wg.link`, `wg.status`, `wg.dump`). Details:
  packages/apps/PcNetwork/README.md.

To check on a running device: `adb shell su -c 'wg show'`, `adb shell dumpsys connectivity | grep -A3 VPN`,
`adb shell ip rule`, `logcat -s PcNetworkVpn pc-netctl`.

</details>

## Cast receiver

Off by default, in both editions. The Cast receiver app (packages/apps/PcCastReceiver) or its Quick Settings tile
turns receiving on for 10 minutes or until it is turned off. Two receivers, each with its tick:

- **Videos, music and photos from apps**: a DLNA/UPnP media renderer on every network the computer is on (Wi-Fi and
  Ethernet). The cast or "play to" button of apps like VLC, BubbleUPnP, Kodi, Windows "Cast to device" and many
  gallery and music apps sends what they play, and it plays here in a window, with the phone as the remote.
- **Screen mirroring**: a Miracast (Wi-Fi Display) sink. Samsung Smart View, Xiaomi Cast, Huawei and Honor Wireless
  projection, other Android phones with Screen mirroring, and Windows 10 and 11 (Win+K) show their screen here. It
  needs [Wi-Fi Direct](Hardware-Connectivity-and-Cameras#wi-fi) turned on (Settings > Network & internet > Internet > Network preferences >
  Wi-Fi Direct, then a restart) on a radio with a P2P device. HDCP is not supported, so protected video (Netflix,
  Prime Video, Disney+ and other paid video) stays on the phone. Pixel phones and others that only have Google Cast
  cannot mirror here.

The first cast from a device asks with a notification (Accept or Decline). Google Cast is Google's proprietary
protocol and is not offered. The app runs in the person's user only. How it works, and what is not done:
packages/apps/PcCastReceiver/README.md.

---

**Related pages:** [Wi-Fi, Bluetooth & Mobile Data](Hardware-Connectivity-and-Cameras) · [System Apps (PcFiles, PcPrint, PcNetwork, CapivaConnect, PcQuickShare)](Sources-and-Projects#apps-and-projects)
