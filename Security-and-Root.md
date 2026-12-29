UEFI Secure Boot (shim + MOK), optional data encryption, USB protection while locked, App lock, and Root access / KernelSU.

**Contents**

- [Secure Boot](#secure-boot)
- [Data encryption](#data-encryption)
- [USB protection while locked](#usb-protection-while-locked)
- [App lock](#app-lock)
- [Root access](#root-access)

---

## Secure Boot

UEFI boots with Secure Boot on through [shim](https://github.com/rhboot/shim) and a Machine Owner Key (MOK):

```
firmware (Microsoft's keys) -> shimx64.efi (Fedora's, signed by Microsoft)
    -> grubx64.efi (signed with your key, SBAT inside) -> kernel (signed with your key, verified by shim for GRUB)
    -> kernel modules (signed with your key at modules_install; the kernel embeds the certificate)
```

The first start with Secure Boot on: shim cannot verify GRUB yet and opens MokManager. Press Enter on the
error, then any key within 10 seconds, choose "Enroll key from disk", the `LINEAGE_PC` volume and
`ENROLL_THIS_KEY_IN_MOKMANAGER.der`, then "Continue", "Yes" and "Reboot". From then on that computer boots
every build signed with the same key. The ISO carries the same steps in pt-BR and English as
`SECURE_BOOT.txt` (root of the stick's EFI partition and `lineage/`), and its GRUB menu shows them in
"Secure Boot: help (ajuda)". The installer puts shim, MokManager, the signed GRUB and the `.der` in
`EFI/LineageOS` and points the UEFI boot entry at shim; when the key is not enrolled it offers to queue the
enrollment (as `mokutil --import` does), so the next start only asks to confirm it with a password.

<details>
<summary>Signed GRUB, memdisk theme & <code>grubenv</code> details</summary>

The signed GRUB has every command the menu uses built in (`INSTALL_GRUB_MODULES` in `iso/build_iso.py`), `loadenv`
included: "Remember the last choice" in the startup menu calls `load_env`/`save_env` on a 1024-byte `grubenv` next
to `grub.cfg`. Without that module GRUB printed an error at every start (Secure Boot loads no module from disk).
Updates never replaced the GRUB on the ESP, so installs from before it kept one without `loadenv`: an update made
with `make_update.py --bootloader` carries shim, MokManager and the freshly signed GRUB, and pc-installd refreshes the
ESP from it (docs/UPDATES.md, "The loaders on the ESP"). Installers up to 20261208-0310 refuse such a package.
The signed GRUB also carries the menu's fonts (`fonts/pc-16|24|32|40.pf2`, from Roboto, `external/roboto-fonts`, a proportional face that renders cleaner in 1-bit pf2 than the thin mono one) and a
gfxmenu theme with the capybara (`theme/`, `iso/grub_theme.py`) in a memdisk built into the image, since Secure Boot
refuses fonts read from the disk; pc-installd picks the size from the panel. gfxmenu lists entries in one column
(no horizontal layout without patching GRUB), so the theme is a vertical list with icons and the mascot beside it.
`iso/test_grub_menu.py` boots that GRUB (unsigned, Secure Boot off) in QEMU+OVMF to look at the menu.
pc-installd keeps `grubenv` only where GRUB can write it in place (ext4 and the ESP's vfat); on f2fs, btrfs, ntfs,
exfat and the like the menu has no `save_env` and the startup menu page says remembering is unavailable.

</details>

### Secure Boot keys for your build

Every build is signed with the builder's own key pair; nothing in the tree holds one.

1. Generate it once: `device/pc/pc_x86_64/secureboot/make_keys.sh`. It writes to `$PC_SECUREBOOT_KEYS`
   (default: `keys/` beside the source tree, e.g. `~/android/keys` for a tree in `~/android/lineage`) and
   refuses a directory inside a git work tree. `PC_SECUREBOOT_NAME` sets the name MokManager shows.
2. Keep the private key out of git and never publish it: `pc-secureboot.key` and `pc-secureboot.pem` (key +
   certificate). Back them up: a new pair means every computer has to enroll again.
3. Build the kernel and the ISO with the same `PC_SECUREBOOT_KEYS`: `build_kernel.sh` signs the modules with
   `pc-secureboot.pem`, `build_iso.py` signs GRUB and the kernel with `pc-secureboot.key`/`.crt` and copies
   `pc-secureboot.der` to the ISO as `ENROLL_THIS_KEY_IN_MOKMANAGER.der`.
4. Users enroll your `.der` in MokManager (above), once per computer.

A build without keys is refused before anything is built, with the missing files and what to run.
`PC_SHIM_DIR` points the ISO build at another `shimx64.efi` + `mmx64.efi` pair (default
`out/secureboot/shim`, filled by `fetch_shim.sh`, which pins the files' SHA-256).

<details>
<summary>Kernel lockdown/IMA behavior & QEMU Secure Boot tests</summary>

### What Secure Boot changes in the kernel

- Upstream 7.2 has no `CONFIG_LOCK_DOWN_IN_EFI_SECURE_BOOT` (a Fedora patch; the line in Fedora's config
  has no effect), so the lockdown LSM stays at `none`: kexec, `/dev/mem`, debugfs, BPF and the rest behave as
  without Secure Boot. Checked in QEMU: `/sys/kernel/security/lockdown` reads `[none]`.
- IMA's architecture policy (`CONFIG_IMA_ARCH_POLICY`, Fedora's) sees Secure Boot and turns on module and
  kexec signature enforcement: `/sys/module/module/parameters/sig_enforce` reads `Y`. That is why every
  module is signed (`CONFIG_MODULE_SIG_ALL`); `MODULE_SIG_FORCE` stays off, so without Secure Boot unsigned
  modules still load. Android needs no kexec.
- `BoardConfig.mk` sets `BOARD_DO_NOT_STRIP_VENDOR_MODULES`: the build's own strip would drop the signature.
- shim mirrors the MOK list to the kernel, which loads it into its platform and machine keyrings.

### Checking it

`secureboot/sb_boot_test.py out/lineage-pc.iso` boots the ISO in QEMU with OVMF's Secure Boot firmware and
Microsoft's keys (1 GiB, no display): the first start refuses GRUB and the test enrolls the key in MokManager
the way a user does; then the stick and the DVD boot the kernel ("Secure boot enabled" in its log), and
SeaBIOS boots it from the DVD and the stick. Also checked by hand in QEMU: GRUB refuses an unsigned kernel
("bad shim signature"), and a key queued by pc-installd's MokNew/MokAuth code is enrolled by MokManager after
its password and then shows up in `MokListRT`.

</details>

## Data encryption

**Off by default.** Enable **Encrypt data** in the installer during a fresh install to enable Android File-Based Encryption (FBE) on `data.img` or an ext4 `userdata/` folder (**Settings > Security** shows *Encrypted*).

- Existing unencrypted installs cannot be converted in place (back up and reinstall without keeping data).
- **Security note:** PCs run AOSP's software KeyMint without a hardware TEE/TPM lockout counter, so use a **strong password or passphrase** (not a short PIN/pattern) if protecting against physical theft.

<details>
<summary>Technical details (state matrix, filesystems, KeyMint updates & TPM notes)</summary>

Data encryption is **off by default**. A person who wants it turns on **Encrypt data** in the installer when
installing, and the new data is encrypted with Android's file-based encryption (FBE): each person's files, and their
names, are encrypted with a key that only exists in the clear while that person is signed in with their PIN, pattern
or password, as on a phone. Settings > Security shows "Encrypted".

- **The opt-in.** The installer's switch (off unless touched, only for new data) makes `pc-installd` write an empty
  file, `pc-encrypt`, in the install folder's `metadata/`, which pc-init mounts as `/metadata`.
  `rootdir/pc-crypto.sh` (init.pc.rc, `on fs`) reads it. An install without the file stays unencrypted, as before.
  The switch is offered for the data image (`data.img`) and for a `userdata/` folder on an ext4 partition: for the
  folder the installer first turns on the partition's ext4 `encrypt` feature (`tune2fs -O encrypt`, partition
  unmounted). On any other file system it removes the marker. A new install, or one whose data was removed, is the only
  way to get encryption: an update or an install that keeps its data never changes it.
- **What decides, by what `/data` holds and the marker:**

  | `/data` | no marker | marker `/metadata/pc-encrypt` |
  |---|---|---|
  | new (no `/data/misc` yet) | not encrypted | encrypted, if the file system can hold it |
  | already encrypted (`/data/unencrypted`) | stays encrypted | stays encrypted |
  | used without encryption | stays as it is | stays as it is |

- **Which data can be encrypted**: `data.img` made by the installer (ext4 with the `encrypt` feature,
  `-O verity,encrypt`; the feature alone encrypts nothing) and the persistent live USB's `userdata.img` (also made
  with the feature, but it has no marker, so it stays unencrypted). A `userdata/` folder is encrypted only when the
  file system it sits on has the ext4 `encrypt` feature (or f2fs's), which the installer gives an ext4 partition when
  asked; tmpfs (the live ISO without persistence), NTFS,
  exFAT and btrfs cannot hold encrypted files and stay as they are.
- **Existing data cannot be converted.** FBE cannot be turned on over files that exist: vold sets an encryption
  policy on `/data/data`, `/data/misc` and the other directories, and the kernel refuses a policy on a directory that
  is not empty, which would reboot the PC at every start. So the choice exists only when the data is new (a new
  install, or one whose data was removed); adding the marker to an install with data changes nothing. To encrypt an
  existing install, back up and install again without keeping the data. The marker's answer becomes
  `ro.crypto.state` and `ro.crypto.type`. pc-init can now erase the data (see [Factory reset](Installation-and-Setup#factory-reset)), but an "Encrypt" button
  that writes the marker and erases the data from a running system is not done.
- **How**: `rootdir/fstab.pc` has a `/data` line with `fileencryption=aes-256-xts:aes-256-cts:v2` that vold reads
  (nothing mounts from it; pc-init mounts `/data`). The kernel already has `FS_ENCRYPTION`, inline crypto and the
  AES-NI/XTS code. There is no metadata encryption (it needs `dm-default-key`, which only Android's common kernels
  have): file contents and names are encrypted, sizes, timestamps and the directory layout are not. `/metadata` (the
  install folder's `metadata/`, with the boot logs), the system image and the boot files are not encrypted either.
  A CPU without AES instructions runs AES in software (slow); Adiantum is not selected.
- **Updates and "previous system".** vold keeps the keys in `/data/unencrypted` and `/data/misc/vold`, wrapped by
  KeyMint. An update with a newer security patch upgrades them to its patch level; AOSP's KeyMint then refuses them
  to an older system, which would leave "previous system" unable to open the data. Our patch
  `patches/system/keymaster` lets the software KeyMint use keys of a newer patch level as they are (it has no
  rollback protection to keep). The check runs in the older system, so the previous system must itself be a build
  with this patch.
- **First start message.** pc-init cannot read file names in encrypted data, so it takes `/data/system_de/0`
  (made by vold on the first start, in a folder that is never encrypted) as "started before" when
  `/data/unencrypted` exists.
- **What the protection is worth without a TEE.** Android ties each person's key to their credential through
  the synthetic password: the credential is stretched with scrypt and combined with a KeyMint key and a Gatekeeper
  handle. A phone has the keys and the guess counter in a secure processor; a PC here has none. KeyMint is AOSP's
  software implementation (`android.hardware.security.keymint-service`, "Insecure KeyMint HAL"), whose root key is
  a constant (all zeros), and Gatekeeper and its failure counter are software on the same disk. Someone who holds
  the disk can therefore guess credentials offline at the speed of scrypt, with no limit on attempts. A long
  password or passphrase protects the files; a 4 to 6 digit PIN or a pattern does not. A person without any
  credential, and the system user's device-encrypted storage (the login screen, apps' device-protected data), have
  keys that open without a secret: they are not protected against a stolen disk. The machine must also be off or
  signed out when it is taken: a signed-in person's key is in memory.
- **TPM**: the kernel has the TPM 2.0 driver and trusted keys. The right fix is to seal KeyMint's root key (and a
  Weaver-like slot with the TPM's lockout counter) in the TPM, bound to the Secure Boot state, as BitLocker and
  systemd-cryptenroll do; that makes the disk useless without this motherboard and rate-limits PIN guesses. Not
  done: it needs a TPM client in the Rust KeyMint TA and hardware to test on. MacBooks have no TPM (T2 Macs have a
  Secure Enclave Linux cannot use).

</details>

## USB protection while locked

**Off by default** (**Settings > Security**, `persist.sys.pc.usb_lock.enabled`). When enabled, new USB devices plugged in while the screen is locked receive no driver until you unlock — while already-connected devices, internal ports, keyboards, mice, Bluetooth adapters and USB hubs continue working so you can always unlock.

<details>
<summary>Technical details (<code>usblock/</code> daemon, root hub rules & limits)</summary>

Off by default. When it is on (Settings > Security, `persist.sys.pc.usb_lock.enabled`; until that switch ships,
`setprop persist.sys.pc.usb_lock.enabled true` as root), USB devices plugged in while the screen is locked are seen
by the kernel but get no driver until the screen is unlocked, as USBGuard does on Linux desktops. A USB stick, a
network adapter or a "keyboard" that types commands by itself plugged into a locked PC does nothing until the person
unlocks it. Devices that were there when the screen locked keep working; nothing is ever unplugged or turned off.

What still works while locked, so the PC can always be unlocked:

- USB keyboards and mice (interfaces of the HID boot class: 3/1/1 and 3/1/2), Bluetooth adapters (224/1/1, for a
  Bluetooth keyboard) and hubs (a keyboard behind a new hub). A composite device with one of these interfaces is let
  in whole.
- Everything on the PC's internal ports, the ones ACPI marks as hard wired (the built-in camera, fingerprint reader,
  Bluetooth): a built-in device that comes back on a new address after sleep keeps working.

How (`usblock/`):

- `PcUsbLock`, a persistent system app (system uid), publishes the lock screen's state in `sys.pc.usb_lock.locked`
  from `KeyguardManager.addKeyguardLockedStateListener`. The keyguard state is the window manager's, so the system
  user's process sees the person's lock screen (user 10). It only publishes; init decides.
- `pc-usb-lock.rc` starts `pc-usb-lock.sh lock` when the screen locks with the protection on, and stops it and runs
  `pc-usb-lock.sh unlock` when the screen unlocks or the protection is turned off.
- `lock` sets each root hub's `authorized_default` to 2 (internal ports only), keeping the earlier value in
  `/dev/pc-usb-lock`, and once a second looks at the devices with `authorized` 0: their configuration descriptors
  are read by the kernel at enumeration even unauthorized, so the script reads the interface classes from
  `descriptors` and authorizes the keyboards, mice, Bluetooth adapters and hubs. A controller that appears while
  locked (a dock's) is guarded too. Each device it keeps off is logged in the kernel log (`pc-usb-lock: kept off
  until unlock: 1-2 <vendor> <product>`).
- `unlock` gives each root hub its earlier `authorized_default` and authorizes every device left at 0, which binds
  their drivers: a stick plugged in while locked mounts right after the unlock.

Limits: Thunderbolt and USB4 devices have their own authorization (security level of the Thunderbolt domain), which
this does not change; a USB device behind a Thunderbolt dock is covered. A keyboard is let in while locked by design,
so a device that claims to be one still gets in; its other interfaces (storage, network) do too. SELinux: the device
is permissive; the script runs from init like the other vendor scripts and has no domain of its own yet.

</details>

## App lock

**Off by default** (**Settings > Privacy > App lock**). Protects chosen apps behind a separate password/PIN with configurable relock delay, hides app contents in Overview/Alt+Tab/taskbar previews, and redacts notifications. Locking `pcwayland` locks all Linux apps.

<details>
<summary>Implementation notes (<code>AppLockCredentialService</code> & headless user relock)</summary>

Off by default. Settings > Privacy > App lock sets an app lock password, separate from the screen lock (at least 4 characters, so a PIN works),
and a switch per app; opening a locked app asks for that password. Nothing changes until the password is set and an
app is picked. The rest is AOSP 17's App Lock, turned on by `patches/vendor/lineage/0002-release-App-Lock-flags-on-cp2a.patch`
(read-only flags `android.security.app_lock_apis` and `app_lock_core`, plus the removal of a locked app's shortcuts and
widgets from the desktop):

- **The password.** system_server's `app_lock_credential` service (`AppLockCredentialService`) keeps only a scrypt
  hash and its salt in `/data/system/users/<user>/app_lock_credential.xml`. From the fifth wrong password in a row each
  try waits 30 seconds, doubling up to an hour, also after a restart. Removing the password unlocks every app.
- **Locking again.** An app locks again after it leaves the screen, after the delay picked in Lock again (right away,
  5 seconds, 30 seconds, 1, 5 or 15 minutes, or only when the screen turns off), and every app locks when the screen
  turns off or the device locks. AOSP never relocked for a person under a headless system user (the device locked
  listener followed user 0); `TrustManagerService` now tells system_server about every user.
- **No content in previews.** A locked app's tasks get app-theme snapshots (as with FLAG_SECURE), so Overview, the
  taskbar's window preview, Alt+Tab and the starting window show no content; its notifications are redacted by AOSP.
- **Linux apps** run in one Android app (pcwayland): locking it locks every Linux app.

</details>

## Root access

- **KernelSU (on by default):** kernel module built into every image; install the upstream KernelSU Manager APK (v3.3.2+) to grant root or install modules. Disable in **Settings > System > KernelSU** or boot the GRUB entry **without KernelSU** (`pc.ksu=0`). Press **Volume Down 3×** during boot for safe mode if a module breaks startup.
- **Built-in Root access (`su`, off by default):** **Settings > System > Root access** (under Developer options; hidden while KernelSU is active). Leaves no `su` binary anywhere on PATH when off.

<details>
<summary>Technical details (PcRoot mount, KernelSU IBT fix & properties)</summary>

Off by default. Settings > System > Root access (shown while Developer options are on) turns on `su` for apps; each
app then needs your approval in a prompt, remembered in the Root manager app, which also lists the apps that asked
and a log of root use. With the switch off there is no `su` on the device under any name or path a root detector
checks (the client is `/system_ext/bin/pcroot/pcroot-client`, on no PATH, and a root the person adds is not
shadowed); turning the switch on mounts it as `/vendor/xbin/su` and turning it off removes it, in every process,
without a reboot. Details: packages/apps/PcRoot/README.md.

KernelSU is on by default. Its module (`external/kernelsu`, our fork of tiann/KernelSU v3.3.2, built by
`kernel/build_kernelsu.sh` and signed with the builder's key like the other modules) is in every image as
`/vendor/lib/modules/kernelsu.ko`, and pc-init loads it on every start, also after an update of an older install (the
initrd comes with the update). It starts without it when the kernel command line has `pc.ksu=0` (the GRUB entry
"LineageOS (<place>), without KernelSU" in the install's more options submenu, or "LineageOS (without KernelSU)" on the
live ISO) or when Settings > System > KernelSU is off: that switch sets `persist.sys.pc.ksu`, and init
(`rootdir/pc-ksu.rc`) keeps `/metadata/pc-ksu.off` while it is off, which pc-init reads before Android starts.
20261221-1630's module killed init on Intel CPUs with IBT (11th generation and newer, #494): it called kernel functions
found through kallsyms by pointer, and IBT stops an indirect call that does not land on an ENDBR. Our fork calls them as
static calls (a6c89f64), and 20261222-0749 had KernelSU off by default meanwhile; a switch turned off there stays off. Install KernelSU's
manager (upstream's APK, v3.3.2 or newer) to grant root and add modules; without it no app gets root from KernelSU.
If a KernelSU module stops the start, start the entry without KernelSU and turn the switch off, or press the volume
down key three times or more while it starts (KernelSU's safe mode: modules off) and remove the module in the
manager. It is not built into the kernel because it patches the kernel's syscall path at load time, which takes back
a Spectre mitigation (branch history injection) while it is loaded.
With KernelSU running, pc-init sets `ro.pc.ksu=1` (in the ramdisk properties) and Settings hides Root access, so
only KernelSU asks for root; with the switch off, Root access is back after the restart.

</details>
