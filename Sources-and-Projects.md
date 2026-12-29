Manifest sources, out-of-fork patches, all first-party system apps and forks, the repository directory layout, unit tests, and the current To do list.

**Contents**

- [Sources](#sources)
- [Apps and projects](#apps-and-projects)
- [Tree](#tree)
- [To do](#to-do)

---

## Sources

Sync LineageOS 24.0 with the projects of LineageOS for PCs on top. They are listed in
[`local_manifest.xml`](https://github.com/mateusseiboth/android_device_pc_x86_64/blob/lineage-24.0/local_manifest.xml), the same file the ISOs are built from:

```sh
repo init -u https://github.com/LineageOS/android.git -b lineage-24.0 --git-lfs
mkdir -p .repo/local_manifests
curl -o .repo/local_manifests/pc.xml https://raw.githubusercontent.com/mateusseiboth/android_device_pc_x86_64/lineage-24.0/local_manifest.xml
repo sync
device/pc/pc_x86_64/patches/apply.sh
```

`patches/apply.sh` applies patches for projects this tree does not fork (re-run after every `repo sync`; already-applied patches are skipped).

<details>
<summary>Detailed patch & fork technical notes (MediaProvider FUSE, Bluetooth HID, network shares, WireGuard, ksmbd, Mesa/VA-API)</summary>

`patches/apply.sh` applies the few fixes this tree carries for projects it does not fork
(`patches/<project path>/*.patch`, with `git am`, so the original author stays); run it again after every
`repo sync`, it skips what a project already has. Among them: a Bluetooth stack fix that
lets old controllers without Low Energy (Bluetooth 2.1/3.0, such as the Atheros AR3011) turn on with
Classic only, instead of crashing the Bluetooth process in a loop, linkerconfig
letting the system namespace load from `/system/${LIB}/arm`, where Houdini keeps its helper for 32-bit ARM
apps (see [ARM apps](Apps-ARM-and-Google-Services#arm-apps)), and ANGLE ignoring a texture unit at or above
`GL_MAX_COMBINED_TEXTURE_IMAGE_UNITS` in a context without error checking (`EGL_CONTEXT_OPENGL_NO_ERROR_KHR`)
instead of writing past its per-unit arrays, which crashed Genshin Impact on high environment quality (#561).
Fixes that used to be patches here are now commits in our forks (see the Forks table): Mesa's BLORP fix for Sandy
Bridge and older Intel graphics from Mesa 26.1.2 (garbled text and images on Mesa 26.1,
[mesa#15435](https://gitlab.freedesktop.org/mesa/mesa/-/issues/15435)) and svga's RGBA and RGBX window buffers for
VMware (`external/mesa3d`), the default Bluetooth HAL, which spun on short rfkill reads at full CPU and flooded logcat
(Realtek RTL8852BU), and the audio HAL opening the built-in microphone's PCM on SOF cards (Surface Pro 7)
(`hardware/interfaces`), and inputflinger counting a Surface Type Cover as an alphabetic keyboard (`frameworks/native`).
MediaProvider's FUSE daemon (`patches/packages/providers/MediaProvider`) sees what the Linux containers change in
the storage: they write `/data/media/<userId>` through their own mount, past FUSE, and with lookups and
attributes kept forever and a writeback cache, Files and every other app kept a file's old size, date and contents
after a Linux app edited it (#486). Lookups and attributes now last one second, a changed size or date drops the
file's cached pages (`AUTO_INVAL_DATA`) and the writeback cache is off, as on ARC; the cost is a lookup or getattr
per path and second in use. Apps may stat the volume root, `/storage/emulated` (`MediaProvider/0003`): kept forever,
its attributes came from a system process's first stat, and with one second an app's stat got `ENOENT`, which made
ExternalStorageProvider hide every file of the internal storage, so its root showed nothing in every file picker
and in the Linux apps' open and save dialogs (#486). Listing it stays refused.
The file picker is a dialog inside the window of the app that asks for a file, as on the Googlebook: vendor/pc/ui turns
on DocumentsUI's `desktop_ux_phase_2_ro` (the owner's choice on 2026-12-29). The picker as a window of its own
(`patches/packages/apps/DocumentsUI/0001`, #546) is gone, as that flag removes the proxy activity it went through.
With it the picker opens files with a double click, previews one with Space and takes files dragged from other apps.
Apps read and write `/sdcard` files straight on `/data/media` (FUSE passthrough, `persist.sys.fuse.passthrough.enable`
in `device.mk`), not through the daemon one request at a time. MediaProvider speaks the upstream API (backing
ids), but turns it on only where `/sys/fs/fuse/features/fuse_passthrough` reads `supported`, a mark of Android's
kernel changes; `kernel/patches/0093` makes them in our upstream kernel: the file, backing files for a server that
is an app (allowed on a connection mounted in the initial user namespace, that is by vold; Linux containers still
need `CAP_SYS_ADMIN`), and one file open in passthrough mode and through the page cache at once (a photo with its
location removed for an app without `ACCESS_MEDIA_LOCATION` goes through the daemon, while an app with it has it
open in passthrough mode). The daemon's side (`MediaProvider/0002`) keeps to upstream's rules: no
`FOPEN_KEEP_CACHE` with passthrough, no writeback cache, and a backing file that goes with the last open of the
file instead of staying for as long as the kernel keeps the file's node: a file a Linux app replaced (an editor
saving over it) is not read in its old version, and one it deleted frees its space. Redacted and transcoded
files still go through the daemon. `setprop persist.sys.fuse.passthrough.enable false` and a reboot compare both.
The Bluetooth stack also serves every HID service of a Low Energy keyboard or touchpad (before, only the first
was read, so the Brydge 12.3 Pro+ touchpad was ignored and its keyboard stopped after the first touch): the
report maps are joined into one descriptor with unique Report IDs, as found in
[#166](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/166) (the reporter's analysis and the
brydge-fix project by TrafalgarDWolfwood, which has no license, so only its findings were used, no code). It ships
in the Bluetooth module, so it needs a full update, not a test patch.

Forks for the Files network shares: [jsch](https://github.com/mwiede/jsch) (SFTP, tag `jsch-2.28.9`) and
[commons-net](https://github.com/apache/commons-net) (FTP and FTPS, tag `rel/commons-net-3.9.0`), each with an
`Android.bp` on branch `lineage-pc` (`external/jsch`, `external/apache-commons-net`). The kernel builds CIFS and NFS in
(`kernel/config.d/netshares.config`) so the share mounts never wait for a module, and `BoardConfig.mk` adds the
SELinux files of `pc-sharesd` (`packages/apps/PcFiles/daemon/sepolicy/private`).

Forks for the network manager's WireGuard tunnels: [wireguard-tools](https://github.com/mateusseiboth/wireguard-tools)
(`wg`, GPL-2.0) and [wireguard-android](https://github.com/mateusseiboth/wireguard-android) (only the wg-quick parser
and the key classes of its tunnel library, Apache-2.0), each with an `Android.bp` on branch `lineage-24.0`
(`external/wireguard-tools`, `external/wireguard-android`). The tunnel itself is the kernel's WireGuard
(`kernel/config.d/wireguard.config`).

Forks for sharing folders on the network (Files > Sharing): [ksmbd-tools](https://github.com/mateusseiboth/android_external_ksmbd-tools)
(the user space of the kernel's SMB3 server, tag `3.5.7`, only upstream's CI workflow removed) and
[GLib](https://github.com/mateusseiboth/android_external_glib) (tag `2.76.6`) with its meson subprojects
[gvdb](https://github.com/mateusseiboth/android_external_glib_subprojects_gvdb) and
[proxy-libintl](https://github.com/mateusseiboth/android_external_glib_subprojects_proxy-libintl) (the revisions
GLib's wrap files pin), all on branch `lineage-24.0`. aospext builds both (`meson_glib.mk`, `meson_ksmbdtools.mk`)
into the vendor partition; `BoardConfig.mk` turns them on only when the projects are synced.

Forks: [minigbm](https://github.com/mateusseiboth/android_external_minigbm) keeps GloDroid's sources
(from android-generic) with Android 17's build files plus AIDL/stable-C `gbm_mesa` variants;
[aospext](https://github.com/mateusseiboth/android_glodroid_aospext) builds radeonsi without LLVM, links
llvmpipe to the LLVM 16 of AOSP's SwiftShader (`libLLVM16_swiftshader`) and only pulls libva when VA is enabled.
[intel-vaapi-driver](https://github.com/mateusseiboth/android_external_intel-vaapi-driver) is the i965 VA-API driver
of irql-notlessorequal's maintained fork (2.4.6, as Arch ships it; Intel's own 2.4.1 is archived), with an
`Android.bp` and without its hybrid VP9 codec, shipped as `i965_drv_video` next to `iHD_drv_video`
(intel-media-driver, Broadwell and newer): Sandy Bridge, Ivy Bridge, Haswell and Bay Trail get hardware video decode
and encode from it. libva tries iHD first and falls back to i965. Since 2.4.6 i965 lists `DRM_PRIME_2` as well, so
the decoders (cros-codecs) and the H.264 encoder (`codec2/encoder`) import dmabufs that way on it too; the encoder
still falls back to `DRM_PRIME` for a driver that does not list `DRM_PRIME_2`.

</details>

## Apps and projects

Everything below is ours and open source (the repositories are listed in `local_manifest.xml`, except the
two that live outside the Android tree).

**Apps of the system**

| Project | What it is |
| --- | --- |
| [PcInstaller](https://github.com/mateusseiboth/android_packages_apps_PcInstaller) | Installs the system from the live USB stick, and once installed it is **System updates**: updates and patches, from a file or online, add-ons, and firmware updates through fwupd (System updates > Firmware, off by default, see [Firmware updates](Updates-and-Firmware#firmware-updates)). Its root service also sets up **Restart to Windows** on PCs that dual boot (see [Dual boot with Windows: restart to Windows](Installation-and-Setup#dual-boot-with-windows-restart-to-windows)). |
| [PcFiles](https://github.com/mateusseiboth/android_packages_apps_PcFiles) | **Files**, the file manager (it replaces the stock Files app; partitions mounted by Disks show there too). Network shares (Windows/SMB, NFS, SFTP, FTP, WebDAV) are mounted as folders under `~/mnt` for every app and the Terminal, by its root service `pc-sharesd` (SMB and NFS in the kernel, the rest served by Files over FUSE). It also shares chosen folders on the network (SMB server, off until switched on, see [Sharing folders on the network](Networking-and-Sharing#sharing-folders-on-the-network)), keeps encrypted **vault** folders that open with a password (opt-in), and has a short right click menu. |
| [PcTerminal](https://github.com/mateusseiboth/android_packages_apps_PcTerminal) | **Terminal** and Linux containers (Debian, Ubuntu, Fedora, Arch...), with its root service pc-containerd; also an Android shell (`adb shell`-like, root with Rooted debugging on), Android's external drives under `/media` in the containers, and a USB devices and drives page that shares a whole USB device with a container or gives it a USB drive as a whole disk. Its second launcher entry, **Linux App Store**, browses Flathub and installs, updates and removes Flatpak apps in a container. Containers get every host device by default (each class can be turned off per container), can check for package updates (off by default) and start with systemd (off by default), and Linux programs that fill the memory are stopped before Android's apps. Google Antigravity's Linux terminal opens in it (PcTerminal [PR #5](https://github.com/mateusseiboth/android_packages_apps_PcTerminal/pull/5) by ionstorm66). |
| [PcWayland](https://github.com/mateusseiboth/android_packages_apps_PcWayland) | Runs Linux apps as windows of their own (Wayland and X11 with GPU acceleration, sound). |
| [PcPrint](https://github.com/mateusseiboth/android_packages_apps_PcPrint) | **Printers and scanners**: prints to network and USB printers without drivers, scans with eSCL scanners, and with older WS-Scan ("WSD") network scanners when that search is switched on (off by default). Scans are saved as PDF, JPEG or PNG in the Scans folders or in Downloads. **Share this printer** (off by default, on the printer's page) shares a USB printer, a printer with a driver or one added by address with the phones, tablets and computers on the same network as an AirPrint / IPP Everywhere printer (iPhone, Android's default print service, Mopria, macOS, Windows, Linux); new devices ask first. |
| [PcDisks](https://github.com/mateusseiboth/android_packages_apps_PcDisks) | **Disks**: partitions, mounting, formatting, resizing (NTFS with `ntfsresize`, built by `patches/external/ntfs-3g`), labels and disk health, with a daily health check of every disk that notifies when one needs attention and keeps a short history. |
| [PcNetwork](https://github.com/mateusseiboth/android_packages_apps_PcNetwork) | **Network manager**: per app, block Wi-Fi, mobile data, Ethernet, VPN, everything or the background, limit download and upload, and watch which domains each app connects to (blocking one for an app or for all), WireGuard VPN tunnels on its VPN page (a `.conf` file or a QR code, see [WireGuard VPN](Networking-and-Sharing#wireguard-vpn)), and each app's download and upload speed and the apps active now. Reached from Settings > Network & internet and each app's info page. |
| [CapivaConnect](https://github.com/mateusseiboth/android_packages_apps_CapivaConnect) | **CapivaConnect**, the link with your phone (the CapivaConnect phone app, KDE Connect protocol): the phone panel in the status bar with battery, signal, what plays, recent photos, notifications with reply and calls, plus files, links and clipboard both ways. With **Remote control** on for a phone, the phone is a touchpad and keyboard for the PC and can show the PC's screen (**Screen on the phone**, the PC asks each time unless the phone is remembered); **Instant hotspot** offers the phone's hotspot when the PC has no network. Off until switched on in Settings > Connected devices, where a QR code leads to the phone app ([elo](https://github.com/mateusseiboth/elo), 0.4.0). |
| [PcRemote](https://github.com/mateusseiboth/android_packages_apps_PcRemote) | **Remote desktop**: lets another computer connect to this one by RDP, switched on in Settings. |
| [PcAdBlock](https://github.com/mateusseiboth/android_packages_apps_PcAdBlock) | **Ad blocking** for every app, from block lists you add by URL (Settings > Network & internet). |
| [PcRoot](https://github.com/mateusseiboth/android_packages_apps_PcRoot) | **Root access**, off by default: `su`, the root service and a root manager (Settings > System > Root access). Hidden while KernelSU runs, see [Root access](Security-and-Root#root-access). |
| [PcKeyMapper](https://github.com/mateusseiboth/android_packages_apps_PcKeyMapper) | **Key Mapper**: turns keys and the mouse into touches on the screen, per game. `Ctrl+Shift+K` places the controls over the game: taps, a joystick on WASD or the arrows, and aiming with the mouse. |
| [PcGames](https://github.com/mateusseiboth/android_packages_apps_PcGames) | **Games**: one full-screen place for the Android and Linux games, made for the controller, and the instant replay, which keeps the last minutes of the screen and the sound and saves them to Movies/Replays (off until switched on in the hub; a software encoder for graphics cards without one is an option), and the **performance overlay** (FPS, CPU and GPU use, temperatures, power and memory in a corner of the game, off by default). See [Games](Apps-ARM-and-Google-Services#games). |
| [PcClipboard](https://github.com/mateusseiboth/android_packages_apps_PcClipboard) | Clipboard history: texts, images and links copied recently, one click away in the status bar. |
| [PcSound](https://github.com/mateusseiboth/android_packages_apps_PcSound) | **Sound**: where the sound plays (speakers, headphones, each monitor, USB, Bluetooth), for the whole system and for each app, and each app's volume and mute; the microphone of the whole system with a level meter and a sensitivity slider for each microphone; Linux apps as one row or, as an option, one row for each Linux app with a player; and the **Bluetooth speaker** switch (opt-in). The speaker icon on the status bar, a quick settings tile and Settings > Sound. See [Sound output and app volume](Audio-and-USB#sound-output-and-app-volume). |
| [PcQuickShare](https://github.com/mateusseiboth/android_packages_apps_PcQuickShare) | **Quick Share** for the microG edition: sends and receives files, links and text with Android phones over the local network. Off until the person makes this computer visible; the Google apps edition hides it (Google's Quick Share is there). |
| [PcCastReceiver](https://github.com/mateusseiboth/android_packages_apps_PcCastReceiver) | **Cast receiver**: the computer as a screen for phones and other devices. Videos, music and photos sent by phone apps (DLNA) play in a window, and phones and Windows PCs mirror their screen here (Miracast over Wi-Fi Direct). Off until switched on in the app or its Quick Settings tile. See [Cast receiver](Networking-and-Sharing#cast-receiver). |
| [PcSmartPointer](https://github.com/mateusseiboth/android_packages_apps_PcSmartPointer) | **Smart pointer** for the microG edition: shake the pointer or press Meta+G and act on what is under it, see [Smart pointer](Desktop-and-Customization#smart-pointer). Off by default. |
| [PcScreensaver](https://github.com/mateusseiboth/android_packages_apps_PcScreensaver) | The screensaver: a clock and the photos of a folder the person picks (Settings > Display > Screen saver, **Clock and photos**). Off by default. |
| [PcDisplayCapture](https://github.com/mateusseiboth/android_packages_apps_PcDisplayCapture) | The screen picture Google's Magic Pointer asks for (gemini add-on), with the Googlebook's service names. Installed only with the add-on. |
| [PcTaskManager](https://github.com/mateusseiboth/android_packages_apps_PcTaskManager) | **Task manager**: what is running, how much CPU and memory it uses, a way to end an app, and the wakelocks that keep the PC awake. Also the desktop widgets for CPU, memory, disk, network, battery and temperatures, see [Desktop widgets](Desktop-and-Customization#desktop-widgets). |
| [PcWidgets](https://github.com/mateusseiboth/android_packages_apps_PcWidgets) | **Weather and agenda** desktop widgets: the weather from Open-Meteo for a place the person picks (nothing goes online before that), and the week's events from the calendars on the PC. See [Desktop widgets](Desktop-and-Customization#desktop-widgets). |
| [PcDiagnostics](https://github.com/mateusseiboth/android_packages_apps_PcDiagnostics) | **Diagnostics**: live CPU, memory, storage, GPU (Intel and AMD), CPU idle states, battery (power and temperature) and network readings, and testers for the keyboard, touchpad, speakers, microphone, camera and more. In the Google apps edition it also has a Google certification page with the device ID (GSF) to register for the Play Store. |
| [PcTextEditor](https://github.com/mateusseiboth/android_packages_apps_PcTextEditor) | **Text editor** for plain text files. |
| [PcViewer](https://github.com/mateusseiboth/android_packages_apps_PcViewer) | **Viewer**, the default app for images, SVG, PDFs, text, audio and video. PDFs: fill in forms, select and copy text, highlight, underline, draw, add notes and sign (drawn or typed), then save. **Select text** (Ctrl+T) reads the words of a picture or screenshot offline with Tesseract (external/tesseract and external/leptonica forks), so they can be selected and copied; the English and Portuguese language files (about 6 MB) are downloaded only after the person agrees. |
| [PcClocks](https://github.com/mateusseiboth/android_packages_apps_PcClocks) | Lock screen clock styles for the style picker. |
| [PcLogin](https://github.com/mateusseiboth/android_packages_apps_PcLogin) | The login screen: the people who use the PC, each with their own PIN, pattern or password if they set one. There is no swipe lock screen: without one of those a user goes straight in, and Settings doesn't offer "Swipe". |

**Outside the Android tree**

| Project | What it is |
| --- | --- |
| [rdp-client-android](https://github.com/mateusseiboth/rdp-client-android) | A Remote Desktop (RDP) client for any Android, also published on its own. |
| [lineage-pc-updates](https://github.com/mateusseiboth/lineage-pc-updates) | The update list the System updates app reads, with the changelog. |

<details>
<summary>Forked repositories (33 LineageOS, AOSP and upstream forks)</summary>

**Forks** (changes to LineageOS, AOSP and other projects, credited in each one)

| Project | What it is |
| --- | --- |
| [frameworks/base](https://github.com/mateusseiboth/android_frameworks_base) | The desktop: status bar with media chip (equalizer and title, a click opens the media player), clipboard button, notification cards, windows, task bar, Single bar, lid and power button behavior (SystemUI, WM Shell and the window manager). |
| [Launcher3](https://github.com/mateusseiboth/android_packages_apps_Launcher3) | The desktop (icons, files and apps dropped on it, Linux apps), app list and task bar, icon packs and per-app icon and name editing. |
| [vendor/pc/ui](https://github.com/mateusseiboth/android_vendor_pc_ui) | The desktop's overlays and feature flags, and `PcUiCompose`, the Compose library our apps share (mouse drag scrolling and the scrollbar). |
| [Settings](https://github.com/mateusseiboth/android_packages_apps_Settings) | Settings for a computer: monitors, battery only when there is one, remote desktop, Power (profile, turbo, idle states, power limits, fan curve, power button), screen timeout on battery and when plugged in on a laptop, Single bar, Root access, KernelSU, ad blocking and the network manager's pages, and Adaptive brightness only on a PC with a light sensor. |
| [SetupWizard](https://github.com/mateusseiboth/android_packages_apps_SetupWizard) | The first-boot setup (PC setup pages, see [First-run setup](Installation-and-Setup#first-run-setup)); not shown on the live ISO. |
| [frameworks/native](https://github.com/mateusseiboth/android_frameworks_native) | SurfaceFlinger with two screens: the built-in one paces the frames. |
| [Connectivity](https://github.com/mateusseiboth/android_packages_modules_Connectivity) | Local network access for the Linux containers. |
| [drm_hwcomposer](https://github.com/mateusseiboth/android_external_drm_hwcomposer) | Screen output on any GPU (opens every DRM card, smooth on two monitors, modesets only when needed). |
| [minigbm](https://github.com/mateusseiboth/android_external_minigbm) | Graphics buffers for every GPU through Mesa (gbm_mesa), with Android 17's AIDL allocator and aligned NV12 and YV12 strides for cameras and decoders. |
| [aospext](https://github.com/mateusseiboth/android_glodroid_aospext) | Builds Mesa inside the Android build. |
| [adb](https://github.com/mateusseiboth/android_packages_modules_adb) | adb root for the signed-in user. |
| [logging](https://github.com/mateusseiboth/android_system_logging) | System apps read the logs without a consent dialog. |
| [FreeRDP](https://github.com/mateusseiboth/FreeRDP) | FreeRDP, the RDP library behind the remote desktop and the RDP client. |
| [iptsd](https://github.com/mateusseiboth/iptsd) | The touch screen and pen of Surface devices (linux-surface's daemon, built for Android). |
| [linux-surface](https://github.com/mateusseiboth/linux-surface) | The Surface kernel patches `build_kernel.sh` takes (see [Surface devices](Surface-Devices)). |
| [Mesa](https://github.com/mateusseiboth/android_external_mesa3d) | AOSP's Mesa with our fixes (nouveau, VMs, hasvk, the panel's render node, BLORP on old Intel graphics, svga window buffers). |
| [hardware/interfaces](https://github.com/mateusseiboth/android_hardware_interfaces) | The audio HAL on a PC's sound cards (the PCM each device names, headset jack, HDMI and DisplayPort from the display's ELD, built-in microphone processing), the external camera HAL for webcams, and Bluetooth and health HAL fixes. |
| [frameworks/av](https://github.com/mateusseiboth/android_frameworks_av) | Bit-perfect audio policy for USB DACs. |
| [Wifi](https://github.com/mateusseiboth/android_packages_modules_Wifi) | Wi-Fi power save, PNO, UWB and Wi-Fi after the hotspot. |
| [cros-codecs](https://github.com/mateusseiboth/android_system_cros-codecs) and [cros-libva](https://github.com/mateusseiboth/android_external_rust_cros-libva) | Hardware video decoding over VA-API, with i965's DRM_PRIME import and decoder fixes. |
| [intel-vaapi-driver](https://github.com/mateusseiboth/android_external_intel-vaapi-driver) | The i965 VA-API driver for Intel graphics older than Broadwell (see "Sources"). |
| [Recorder](https://github.com/mateusseiboth/android_packages_apps_Recorder) | Reports a microphone it cannot open instead of crashing (a desktop PC may have none). |
| [KernelSU](https://github.com/mateusseiboth/KernelSU) | KernelSU's module for our kernel (see [Root access](Security-and-Root#root-access)). |
| [broadcom-wl](https://github.com/mateusseiboth/broadcom-wl-linux-mainline) | Broadcom's wl for the BCM4352, BCM4360 and the chips b43 has no firmware for. |
| [xone](https://github.com/mateusseiboth/xone) | The Xbox Wireless Adapters and the controllers paired with them, built out of tree by `kernel/build_xone.sh` (branch `lineage-pc`, see [Game controllers](Hardware-Input-Sensors-and-Devices#game-controllers)). |
| [libmspack](https://github.com/mateusseiboth/libmspack) | Its CAB decompressor and `pc-cabextract`, which unpack the Xbox Wireless Adapters' firmware from Windows Update (branch `lineage-pc` adds an `Android.bp`). |
| [macbook12-audio-driver](https://github.com/mateusseiboth/macbook12-audio-driver) | The speakers and headset of the 12-inch MacBook (CS4208), ported to our kernel as `kernel/patches/0120` (branch `lineage-pc`). |
| [nearby](https://github.com/mateusseiboth/nearby) | Google's Nearby, only the Quick Share wire format protos PcQuickShare speaks (branch `pc` adds an `Android.bp`). |
| [tesseract](https://github.com/mateusseiboth/android_external_tesseract) and [leptonica](https://github.com/mateusseiboth/android_external_leptonica) | Offline text recognition for the Viewer's Select text. |
| [wireguard-tools](https://github.com/mateusseiboth/wireguard-tools) and [wireguard-android](https://github.com/mateusseiboth/wireguard-android) | `wg` and the wg-quick parser and key classes behind the network manager's WireGuard tunnels. |
| [ksmbd-tools](https://github.com/mateusseiboth/android_external_ksmbd-tools) and [GLib](https://github.com/mateusseiboth/android_external_glib) | The user space of the kernel's SMB3 server, for sharing folders from Files (GLib with its subprojects [gvdb](https://github.com/mateusseiboth/android_external_glib_subprojects_gvdb) and [proxy-libintl](https://github.com/mateusseiboth/android_external_glib_subprojects_proxy-libintl)). |
| [fwupd](https://github.com/mateusseiboth/fwupd) and [fwupd-efi](https://github.com/mateusseiboth/fwupd-efi) | The firmware updates daemon (its Android binder build) and the UEFI capsule loader, see [Firmware updates](Updates-and-Firmware#firmware-updates). |

</details>

## Tree

| Path | What |
|---|---|
| `kernel/` | kernel config fragments, `fetch_microcode.sh` (CPU microcode for the early loader), our kernel patches (`patches/`, and `patches-on-surface/` for files the linux-surface series adds), `kconfig.py` (merge/check against android-base.config), build and firmware scripts |
| `initrd/` | `pc_init.c`, the initrd's `/init` |
| `iso/` | `build_iso.py`: live ISO (BIOS and UEFI with Secure Boot); also builds the installed system's GRUB (`grubx64.efi`, and `grub-pc/` for BIOS) |
| `secureboot/` | `make_keys.sh` (your key pair), `fetch_shim.sh` (Fedora's shim), `secureboot.py` (key and shim lookup, SBAT, layout), `sb_boot_test.py` (QEMU check) |
| `vulkan/` | `vulkan.pc`: picks the Mesa Vulkan driver from the GPU's DRM driver (Intel: anv Gen9+, hasvk Gen8, Gen7 with the opt-in `vendor.pc.gpu.hasvk_gen7`, none Gen6-; NVIDIA: NVK from Turing, from Kepler with the opt-in `vendor.pc.gpu.nvk_older`, none before; virtio-gpu: Venus when the host has it); `pc-vulkan-probe`: the same lookup, for the Vulkan features at boot |
| `gles/` | `pc-gles-probe`: the highest OpenGL ES version the GPU's Mesa driver runs, for `ro.opengles.version` at boot (`rootdir/pc-opengles.sh`) |
| `gbm_mesa_wrapper/` | builds minigbm's wrapper around Mesa's GBM |
| `rootdir/` | `init.pc.rc`, `ueventd.rc`, fstab and the boot scripts (`pc-drivers`, `pc-gpu-power`, `pc-opengles`, `pc-modprobe`, `pc-audio`, `pc-wakeup`, `pc-bootlog`) |
| `terminal/` | KVM detection (`pc-hypervisor.sh`) and default permissions for the AVF terminal |
| `sensors/`, `lights/` | the sensors HAL (IIO accelerometer, gyroscope, magnetometer, rotation vector and light sensor) and the backlight HAL |
| `codec2/` | hardware video: `bridge/` (cros-codecs' VA-API decoders behind a C interface), `encoder/` (H.264 on libva) and `service/`, the Codec2 HAL on top of both. `pc_vadec_try` and `pc_vaenc_try` try a driver without it; `tools/av1-check/` is the AV1 check kit of #472: `pc-av1-check.sh` runs `pc_vadec_try` (the VA driver's read, and with `gl` the GPU's read through an EGL dmabuf import) and `pc_av1_bq_try` (system_ext, the Codec2 decoder into an AImageReader as Chrome does) over a few streams and says which step corrupts the picture. The kit's own copies of the two tools (`bin/` beside the script) go first when they start, `pc_vadec_try` from `/data/local/tests/vendor`, which the linker treats as a vendor directory, so it finds `libpc_vadec.so` (from the kit folder it did not start, kit 4); a tool that decodes nothing leaves its step not judged instead of failing it. `pc_av1_bq_try` starts a binder thread pool, without which the Codec2 HAL's frames never reached it. Its `vk` mode (kit 6, #472, #550) reads each image as Chrome's GPU process does on Vulkan: the AHardwareBuffer imported with `VK_ANDROID_external_memory_android_hardware_buffer`, sampled through a `VkSamplerYcbcrConversion` with the identity model and put back together as I420, so it compares with the reference MD5s; `--vkinfo` prints the Vulkan device. The script ends by collecting the Vulkan device, the decoder's gralloc layout lines, Mesa's messages and Chrome's GPU lines, and its last four lines are one per step (va, gl, bq, vk) |
| `touch/` | `pc-iptsd`: iptsd for Surface touch screens and pens |
| `patches/` | fixes for projects we do not fork, applied by `apply.sh` |
| `addons/` | `make_addon.py`, the add-on zips (no Google services, Google's apps, Gemini) |
| `docs/` | `UPDATES.md` (update and patch format) and the screenshots |
| `bootlog/` | `pc-bootlog`, the boot screen that shows the live log (off by default) |
| `bootanimation/` | `bootanimation.zip`, CapivaOS's boot animation |
| `power/` | `android.hardware.power-service.pc`, the Power HAL (profiles, battery tuning, charge limit) |
| `modem/` | `pc-modemd` (the WWAN modem's daemon: MBIM data session, GNSS strategies), `android.hardware.gnss-service.pc` (the GNSS HAL) and `PcModem` (the app that gives Android the modem's network) |
| `kernel/build_wl.sh` | builds Broadcom's `wl` against the kernel and installs it, signed, with the in-tree modules |
| `kernel/build_facetimehd.sh` | clones patjak's `facetimehd` at a pinned commit, builds it against the kernel and installs it, signed, with the in-tree modules |
| `kernel/build_vd55g0.sh` | clones ST's `vd55g0` driver (the Surface Pro 9 IR camera) from our fork at a pinned commit, builds it against the kernel and installs it, signed, with the in-tree modules |
| `kernel/build_xone.sh` | clones xone (the Xbox Wireless Adapters) from our fork at a pinned commit, builds its wireless side against the kernel and installs it, signed, with the in-tree modules (`KERNEL_XONE=0` leaves it out) |
| `kernel/build_kernelsu.sh` | builds KernelSU's module from `external/kernelsu` against the kernel and installs it, signed, with the in-tree modules (`KERNEL_KSU=0` leaves it out); `kernel/patches/0069` exports what it calls |
| `audio/`, `wifi/`, `camera/` | HAL configuration; `wifi/pc-radios.sh` turns Wi-Fi back on when a laptop's Wi-Fi key lifts the radio's hardware block (Android does not follow rfkill); `wifi/pc-radio-keys` sends the airplane mode, Wi-Fi and Bluetooth keys to Android's switches instead of rfkill-input |
| `keyboard/` | the AT keyboard's IDC, and `pc-keymap`, which names a laptop's extra keys from systemd's keyboard hwdb (`60-keyboard.hwdb`, LGPL-2.1-or-later, `NOTICE.md`) and our own records for machines it does not list (`61-pc-keyboard.hwdb`) |
| `sepolicy/` | vendor policy, and system_ext policy in `sepolicy/public` and `sepolicy/private` (SELinux is permissive while it is completed) |
| `health/` | `android.hardware.health-service.pc`, the health HAL (see [Battery](Power-Battery-and-Kernel-Tuning#battery)) |
| `browser/` | `fetch_chromium.sh` and `chromium.mk`, the default browser (see [Default browser](Apps-ARM-and-Google-Services#default-browser)) |
| `a11y/` | `fetch_a11y.sh`, `a11y.mk` and `pc-espeak-voices.sh`: BackTalk and eSpeak NG (see [Screen reader and speech engine](Apps-ARM-and-Google-Services#screen-reader-and-speech-engine)) |
| `editions/` | the overlays, overlay configs, preferred apps and `PcPreferredApps` that differ between the microG and the Google apps edition |
| `ndk-translation-fixes/` | the byte patches for libndk_translation (see [ARM apps](Apps-ARM-and-Google-Services#arm-apps)) |
| `usb/hal/` | USB HAL over `/sys/class/typec`: USB-C ports, roles and partners |
| `usblock/` | USB protection while locked: `PcUsbLock` (publishes the lock screen's state) and `pc-usb-lock.sh`/`pc-usb-lock.rc` (keep new USB devices off while locked) |
| `usbmodeswitch/` | `pc-usb-modeswitch`, which takes USB Wi-Fi dongles out of their driver CD mode |
| `waydroid_x86_64/` | the board files of the `lineage_waydroid_x86_64` target (see [Waydroid images](Building-from-Source#waydroid-images)) |

Tests: `python3 -m unittest` in `kernel/`, `initrd/`, `iso/`, `secureboot/`, `vulkan/`, `terminal/`, `bootlog/`, `touch/`, `rootdir/`, `addons/` and `waydroid_x86_64/`, and `test_local_manifest.py` at the root; `secureboot/sb_boot_test.py` boots an ISO in QEMU.

## To do

Not started, in rough order:

- **Panel self refresh state**: i915 reports it only in debugfs, which apps cannot read.
- **Sound from Steam games** in PcWayland (see its README).
- **More native proxies for arm64 apps** (#700): libm's math functions (the translator proxies only `expf` and
  `powf`, so `sinf`, `cosf`, `atan2f` and `logf` run translated), libz, and `memmove` and the pthread mutex
  functions of libc, built from `frameworks/libs/native_bridge_support` as host `libproxy_arm64_to_x86_64_<lib>.so`
  libraries with their guest stubs. They must match the ABI of Google's proprietary libndk_translation (the
  trampolines and the guest state it expects), which is closed, so each one needs checking against 37.2 r08.
