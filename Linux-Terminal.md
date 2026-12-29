Running Linux containers (Debian, Ubuntu, Fedora, Arch, etc.), Linux desktop apps in PcWayland windows, and Flathub apps via the Linux App Store.

## Linux terminal

**Terminal** ([PcTerminal](https://github.com/mateusseiboth/android_packages_apps_PcTerminal)) runs full Linux containers (Debian, Ubuntu, Fedora, Arch, etc.) with desktop GUI integration via **PcWayland**:

| Feature | Details |
|---|---|
| **Linux App Store** | Second launcher icon; browse, install, update and remove Flathub Flatpak apps inside a container |
| **GUI apps & System tray** | Wayland and X11 apps open as native desktop windows with GPU acceleration, audio, printing and StatusNotifierItem/XEmbed tray icons |
| **Storage & USB** | Android storage is container home, external drives appear under `/media`, and whole USB devices/disks can be passed through from Terminal's USB button |
| **Host devices** | GPUs, USB, serial ports, controllers, cameras, audio outputs and microphones are available by default (toggleable per class) |
| **Options (off by default)** | Container package update checks (`apt`/`dnf`/`pacman`/Flatpak) and `systemd` per container |
| **Android shell** | Built-in `adb shell`-style local shell (root when **Rooted debugging** is on) |

<details>
<summary>Full Linux terminal, PcWayland, AVF & SELinux notes</summary>

**Terminal** ([PcTerminal](https://github.com/mateusseiboth/android_packages_apps_PcTerminal)) runs Linux
containers, in the spirit of distrobox: it installs a distribution from images.linuxcontainers.org and opens
a shell in it. The root service `pc-containerd` runs each container in its own namespaces and cgroup. Linux
apps of the containers open as windows of their own through PcWayland (Wayland, and X11 through the
X11 bundle at `/system_ext/pc-x11`, built from `packages/apps/PcWayland/x11` into `out/pc-x11`).
The details are in the app's README.

- A container's home is the person's Android storage, and the drives Android sees (USB sticks, SD cards)
  show under `/media`, also while plugged in.
- **USB devices and drives** (Terminal's USB button): a whole USB device can be shared with a running container
  (it shows at the same `/dev/bus/usb/BBB/DDD`, so libusb tools such as flashrom work), and a USB drive Android
  mounted can be given to a container as a whole disk (`/dev/sdX` and its partitions, for `fdisk`, `dd`,
  `mkfs`): Android ejects it first and mounts it again when it comes back, is unplugged or the container stops.
  Inside a container, file systems mount only through FUSE drivers (ntfs-3g), not with a plain `mount`.
- **Window buttons**: new containers set GTK's title bar layout to minimize, maximize and close (GNOME's default
  shows only close); a layout the person set stays.
- The Terminal also opens an **Android shell** as `adb shell` gives it; with **Rooted debugging** on in
  Developer options it opens as root, as `adb shell` after `adb root`.
- The kernel carries what containers need: namespaces and cgroups, id-mapped mounts on vfat, exFAT, ext4 and
  ntfs3, System V IPC (Steam, Wine, X11 shared memory), TUN and the bridge, binfmt_misc.
- `device.mk` installs `PcTerminal`, `pc-containerd` and `PcWayland`, and the build adds their SELinux
  policy (`BoardConfig.mk`). The Connectivity fork keeps the containers' local network access.
- The image downloads come from the app, over the network, on the first install of a distribution.
- **Linux App Store** (a second Terminal launcher entry): browse and search Flathub, open an app's page, and install,
  open, update and remove Flatpak apps in a chosen container through pc-containerd. When a container has no Flatpak,
  the store offers to install it with the distribution's package manager. Apps go to the person's own Flatpak
  installation and show in the launcher by themselves. Update notifications are off by default; a switch on the
  Updates tab turns on a daily check of the running containers. Details in PcTerminal's README, "App store".
- **Every device by default**: each container gets every graphics card, USB device, serial port, game controller,
  camera and the other host device classes; each class can be turned off on the container's manage page
  (PcTerminal's README, "Devices"). Every Android speaker, headphone, monitor, USB and Bluetooth output and every
  microphone is a PipeWire sink or source of its own, and Android's cameras work as webcams (PcWayland's README).
- **Package updates** of the containers (apt, dnf, pacman and others, plus Flatpak) with a notification and an Update
  button, off by default (PcTerminal's README, "Updates").
- **Memory**: Linux programs get an OOM score after Android's cached apps, so one that fills the memory is stopped
  before Android's visible apps, SystemUI or the compositor (PcTerminal's README, "Memory").
- **Start with systemd** (per container, off by default), with `systemd --user` for the container's user; the keyring
  keeps passwords without asking, and Ubuntu's apt no longer installs Firefox as a snap (PcTerminal's README,
  "systemd", "Keyring", "Snap and systemd").
- Linux apps' menus and popups can go past their window, a Linux app that inhibits idle (a video) keeps the screen on,
  media keys and Android's media controls reach Linux players, apps show their own window icons, and they print to
  Android's printers through a CUPS backend (PcWayland's README).
- **Google Antigravity**: its Linux terminal requests go to the Terminal (`PcAntigravityRedirect` in our frameworks/base,
  `docs/pc-antigravity.md` there, and the bridge in PcTerminal [PR #5](https://github.com/mateusseiboth/android_packages_apps_PcTerminal/pull/5)
  by ionstorm66).

The Android Virtualization Framework is still in the build (`device.mk` inherits
`packages/modules/Virtualization/build/apex/product_packages.mk`; remote attestation is off, and a PC has no
pKVM, so only non-protected VMs). `terminal/pc-hypervisor.sh` runs at `post-fs`: when the kernel registered
the kvm device (VT-x/AMD-V on in the firmware) it sets `vendor.pc.kvm`, and `init.pc.rc` then sets
`ro.boot.hypervisor.vm.supported` (and the memory balloon property). `terminal/pc-terminal-default-permissions.xml`
grants the AVF terminal its permissions. Containers do not depend on it.

SELinux is permissive. For enforcing, the services' policy lives in system_ext private policy
(`SYSTEM_EXT_PRIVATE_SEPOLICY_DIRS`), as crosvm and virtmgr need.

**System tray**: the tray icons of Linux apps (StatusNotifierItem: Steam, Qt, GTK and Electron apps) show left of the
status icons, in the top bar or at the taskbar's end in the single bar layout. A click activates the app or opens its
menu, a right click (or a long press) opens the menu, the middle button and the wheel go to the app, and passive icons
and those past the fifth are behind an arrow. `pc-tray` in each container's session feeds PcWayland, which SystemUI
binds in the person's user (PcWayland's README, "System tray").
Old X11 apps that only know the XEmbed tray show there too, through `pc-tray-x11`; their menu is the app's own X11
window, so it does not open next to the icon.

</details>
