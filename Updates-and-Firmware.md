OTA updates, single-file patches, developer-signed test patches, and LVFS firmware updates through `fwupd`.

**Contents**

- [Updates and patches](#updates-and-patches)
- [Firmware updates](#firmware-updates)

---

## Updates and patches

An installed system updates from the **System updates** app: a whole update (kernel, initrd and system) or a
small patch for one build, as one signed file, from a file or online. `iso/make_update.py` builds them;
`pc-init` applies a staged update (showing an update screen) and lays patches over the system. The update
keeps the previous system behind the GRUB entry "previous system". The format is in
[docs/UPDATES.md](https://github.com/mateusseiboth/android_device_pc_x86_64/blob/lineage-24.0/docs/UPDATES.md). Contributors can test their own patches on their hardware with **Developer mode**
in System updates: off by default, it accepts patches signed with their own key (`make_update.py keygen` and
`patch --sign-key`; docs/UPDATES.md, "Developer mode").

### Testing your own patches (developer keys)

Developers can build a patch with their own change and install it on their own computer, without the project's
keys. System updates has a **Developer mode** for that. It is off by default, and only the person at the computer
turns it on.

1. Make a key pair once. The private key stays on your computer (0600, in a 0700 folder); the command prints the
   fingerprint the app shows.

   ```sh
   python3 device/pc/pc_x86_64/iso/make_update.py keygen ~/.pc-dev-key
   ```

2. Build a patch for the exact build installed on the test computer (`--base` is that build's system image) and
   sign it with your key. List each changed file with `--file`.

   ```sh
   python3 device/pc/pc_x86_64/iso/make_update.py patch out/my-fix.tar --name my-fix --description "My fix" \
       --base system.img --file system/vendor/bin/hw/android.hardware.health-service.pc \
       --sign-key ~/.pc-dev-key/developer.key
   ```

3. On the test computer, open System updates > Developer mode, read the warning, turn it on and pick
   `developer.pub.pem`. Check that the fingerprint matches the one `keygen` printed.
4. Open `my-fix.tar` in System updates > Patches > Apply a patch and restart. The patch shows as a developer patch.

What a developer key can and cannot do:

- It signs patches only. A whole update or a patch that replaces the startup menu's loaders (`--bootloader`) needs
  the project's key, and `make_update.py` refuses `--bootloader` with `--sign-key`.
- Official patches and updates keep working while Developer mode is on.
- Turning Developer mode off removes the key and every patch signed with it; a restart brings the system back as it
  was.
- With Secure Boot on, a patch that replaces the kernel only starts if its kernel is signed with a key enrolled in
  MokManager. A patch of other files needs no Secure Boot key.

The format, the checks pc-installd runs and the app protocol are in [docs/UPDATES.md](https://github.com/mateusseiboth/android_device_pc_x86_64/blob/lineage-24.0/docs/UPDATES.md),
"Developer mode".

## Firmware updates

**System updates > Firmware** updates UEFI/BIOS firmware, NVMe/SATA drives, docks, USB hubs, touchpads, fingerprint readers and receivers from the [LVFS](https://fwupd.org) via `fwupd`.

- **Off by default:** nothing runs or downloads until switched on, and every update shows release notes and asks for confirmation.
- **Safety checks:** refuses updates below 30% battery, asks for AC power for reboot/capsule updates, and intentionally leaves Secure Boot revocation updates (`uefi_sbat` / `db`/`dbx`/`KEK`) disabled.

Quick adb check (root):

```sh
adb shell setprop persist.sys.pc.firmware 1
adb shell fwupdmgr get-devices
```

<details>
<summary>Architecture, Secure Boot signing & build details (<code>fwupd</code> / <code>fwupd-efi</code>)</summary>

System updates > **Firmware** updates the firmware of the computer and its devices from the
[LVFS](https://fwupd.org), as the Googlebook and Linux distributions do with fwupd: the UEFI firmware (BIOS) through
UEFI capsules, NVMe and SATA disks, touchpads, fingerprint readers, docks, USB hubs, Logitech receivers and the other
devices fwupd supports. It is **off by default**: nothing runs and nothing is downloaded until the person turns the
switch on, and every update asks for a confirmation that shows its release notes and what happens after it.

How it fits together:

- **The daemon** is upstream fwupd's own Android build (`-Dbuild=binder`: Binder instead of D-Bus), from our fork
  `external/fwupd` ([mateusseiboth/fwupd](https://github.com/mateusseiboth/fwupd), branch `lineage-24.0`: upstream
  `main` at 02dff96 until 2027.0 is tagged, plus three upstreamable commits: the Linux-kernel plugins and the UEFI
  capsule plugin build on Android, the NDK path comes from the cross file, and the Android system uid may install).
  `firmware/build_fwupd.sh` builds it with the NDK in a Fedora container (podman), as the X11 bundle is built, with
  `firmware/android_x86_64-pc.ini`, into `out/pc-fwupd/vendor`; `device.mk` copies that into vendor
  (`/vendor/bin/fwupd-binder`, `fwupdtool`, `fwupdmgr`, `/vendor/etc/fwupd`, `/vendor/usr/share/fwupd`). Without
  `out/pc-fwupd` the image builds without it and System updates shows no Firmware card.
- **fwupdx64.efi** (the UEFI program that hands a capsule to the firmware at the next start) comes from our fork
  `external/fwupd-efi` ([mateusseiboth/fwupd-efi](https://github.com/mateusseiboth/fwupd-efi), tag 1.9), built in the
  same container into `out/pc-fwupd/vendor/etc/fwupd/efi/fwupdx64.efi`. With Secure Boot on, fwupd starts it
  through our shim and needs `fwupdx64.efi.signed` next to it: `build_fwupd.sh` signs it on the host with `sbsign`
  and the builder's own Secure Boot key (`$PC_SECUREBOOT_KEYS/pc-secureboot.key`, the key that signs GRUB and the
  kernel). Each builder signs their own; the key never enters the fork. Without the key it stays unsigned, and UEFI
  capsules then work only with Secure Boot off.
- **Starting and stopping**: the switch sets `persist.sys.pc.firmware`. PcInstaller's `pc-installd.rc` then runs
  `pc-installd --mount-esp /mnt/vendor/pc-esp` (the ESP the running install starts from, read-write, only while the
  switch is on) and starts `vendor.fwupd` (`firmware/fwupd-pc.rc`); turning it off stops the daemon and unmounts
  the ESP. fwupd finds that ESP through `EspLocation` and `FWUPD_UEFI_ESP_PATH` (Android has no udisks). State is in
  `/data/vendor/fwupd`.
- **Downloads**: the daemon downloads nothing. System updates fetches the LVFS metadata (`firmware.xml.zst` and its
  `.jcat` signature, from the `lvfs` remote fwupd reports) and each update's cabinet file, and hands fwupd the files;
  fwupd checks the LVFS signature and the checksums (`OnlyTrusted=true`).
- **Interface**: upstream's AIDL (`contrib/android/aidl`, `org.freedesktop.fwupd.IFwupd/default`, VINTF stable). The
  fork's `Android.bp` builds its Java client for PcInstaller; `firmware/fwupd-pc.xml` (vendor manifest) and
  `firmware/compatibility_matrix.pc_fwupd.xml` (framework matrix) declare it. SELinux: `firmware/sepolicy`
  (permissive domain for now, like the rest of the device).
- **Left out on purpose** (`firmware/fwupd.conf`): Secure Boot revocation updates (`uefi_sbat`, and the db/dbx/KEK
  updates of `uefi_boot`) stay off until they are tested with our shim; a revocation can stop the installed system
  from starting.

The page refuses an update on battery below 30%, and asks for the charger for updates that restart the computer or
that the device marks as needing power; fwupd checks the battery again itself. A UEFI capsule is applied at the next
start: the computer starts `fwupdx64.efi` once (BootNext), the firmware flashes, and the next start goes back to the
usual boot order, our GRUB first.

Checking it on a PC over adb (root):

```sh
adb shell setprop persist.sys.pc.firmware 1
adb shell fwupdmgr get-devices          # through the daemon
adb shell fwupdtool get-devices         # without the daemon, for diagnostics
```

</details>
