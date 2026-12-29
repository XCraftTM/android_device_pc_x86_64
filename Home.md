# LineageOS 24.0 for x86_64 PCs — Wiki

Documentation for [`lineage_pc_x86_64`](https://github.com/mateusseiboth/android_device_pc_x86_64): LineageOS (Android 17) on x86_64 PCs, installed into a folder on an existing partition and booted through GRUB.

Each page leads with a concise user summary and settings overview, with full technical, kernel and implementation notes available inside collapsible sections.

- **Repository & Downloads:** [README.md](https://github.com/mateusseiboth/android_device_pc_x86_64#readme)
- **Latest ISO:** [download.capivapp.com.br/ISO/lineageos-pc-latest.iso](https://download.capivapp.com.br/ISO/lineageos-pc-latest.iso)
- **Issues & Hardware Reports:** [GitHub Issues](https://github.com/mateusseiboth/android_device_pc_x86_64/issues)
- **Update & Patch Specification:** [docs/UPDATES.md](https://github.com/mateusseiboth/android_device_pc_x86_64/blob/lineage-24.0/docs/UPDATES.md)

## Getting Started

- **[Installation & Setup](Installation-and-Setup)** — Creating a USB stick, Ventoy multiboot, install layout, persistent live USB, first-run setup, login screen options, factory reset, Windows dual boot, and running in VMs.
- **[Updates & Firmware](Updates-and-Firmware)** — System updates, single-file patches, developer-signed test patches, and LVFS firmware updates (`fwupd`).

## Features & Usage

- **[Desktop & Customization](Desktop-and-Customization)** — Desktop UI, widgets, Single bar, display scaling, font and VRR, wallpapers, app icon/name editing, Device settings, Smart pointer, Alt+F4 and keyboard shortcuts.
- **[Apps, ARM & Google Services](Apps-ARM-and-Google-Services)** — microG, Google apps / WebView / Gemini add-ons, ARM apps (Berberis & Houdini 14), Mobile mode device profiles, Games hub & Key Mapper, Chromium browser, and BackTalk / eSpeak NG.
- **[Linux Terminal](Linux-Terminal)** — Linux containers (`pc-containerd`), PcWayland windows, Linux App Store (Flathub), host device passthrough, and systemd.
- **[Audio & USB](Audio-and-USB)** — Sound panel, per-app volume and routing, bit-perfect USB DAC audio, Studio mic, USB-C/Thunderbolt/USB4, and platform audio/microphone hardware notes.
- **[Networking & Sharing](Networking-and-Sharing)** — SMB folder sharing (`ksmbd`), system-wide ad blocking, WireGuard VPN, and DLNA/Miracast Cast receiver.
- **[Security & Root](Security-and-Root)** — UEFI Secure Boot (shim + MOK), data encryption, USB protection while locked, App lock, and Root access / KernelSU.

## Hardware & Compatibility

- **[Hardware: Graphics & Video](Hardware-Graphics-and-Video)** — Vulkan/OpenGL ES drivers, NVIDIA/NVK, Intel Gen7 `hasvk`, ANGLE fallback, hybrid/discrete GPUs, software graphics, VA-API Codec2, multi-display, CPU requirements and early microcode.
- **[Hardware: Connectivity & Cameras](Hardware-Connectivity-and-Cameras)** — Wi-Fi, Broadcom `wl`/`b43` firmware, Bluetooth and on-device firmware downloads, LTE/GNSS modems, USB webcams, Intel IPU3/IPU6 and MacBook FaceTime HD cameras.
- **[Hardware: Input, Sensors & Devices](Hardware-Input-Sensors-and-Devices)** — IIO sensors, SD/eMMC storage, keyboards and backlights, touchpads and tablet mode, game controllers & Xbox Wireless Adapters, slow drivers/wake-ups, and device-specific hardware notes.
- **[Surface Devices](Surface-Devices)** — `linux-surface` kernel patches, Surface models, `iptsd` touchscreen/pen, and Type Cover quirks.
- **[Tested Devices](Tested-Devices)** — Community-tested laptops, tablets, 2-in-1s, VMs, and desktop motherboards, CPUs and GPUs.

## System & Troubleshooting

- **[Power, Battery & Kernel Tuning](Power-Battery-and-Kernel-Tuning)** — Battery health HAL, Power HAL profiles, boosts, cooling/fan curves, charge limits and adaptive charging, zram/mmd, BORE, MGLRU, `amd-pstate` and sysctls.
- **[Boot, Logs & Debugging](Boot-Logs-and-Debugging)** — Boot animation, live `pc-bootlog`, boot and panic log capture (installed & live USB), network `adb` debugging, wakeup reasons and `pm_trace` sleep debugging.

## Developer Guide

- **[Sources & Projects](Sources-and-Projects)** — `local_manifest.xml`, out-of-fork patches, all first-party system apps and forks, repository tree, unit tests, and To do list.
- **[Building from Source](Building-from-Source)** — Full build chain, standalone kernel builds, Mesa host tools, and Waydroid images.
