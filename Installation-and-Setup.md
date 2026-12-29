How to create a bootable USB stick (or Ventoy multiboot drive), install LineageOS 24.0 into a folder, dual boot alongside Windows, reset the installation, or test it in a virtual machine.

**Contents**

- [Writing the stick](#writing-the-stick)
- [Multiboot sticks (Ventoy)](#multiboot-sticks-ventoy)
- [Layout of an install](#layout-of-an-install)
- [First-run setup](#first-run-setup)
- [First start message](#first-start-message)
- [Login screen options](#login-screen-options)
- [Factory reset](#factory-reset)
- [Dual boot with Windows: the hardware clock](#dual-boot-with-windows-the-hardware-clock)
- [Dual boot with Windows: restart to Windows](#dual-boot-with-windows-restart-to-windows)
- [Trying it in a VM](#trying-it-in-a-vm)

---

## Writing the stick

Write the ISO as a disk image (Rufus's DD mode, balenaEtcher, `dd`). Rufus's ISO mode copies the files to a FAT32 or
NTFS stick (`system.img` is an EROFS image under FAT32's 4 GB): the ISO holds the EFI partition's files in `EFI/BOOT` for it, and its GRUB
finds the stick by `lineage/install-live.id` when the ISO's UUID is not there.

## Multiboot sticks (Ventoy)

- Copy the ISO straight onto a Ventoy stick; both **normal mode** and **GRUB2 mode** are supported.
- Removable drives (USB, SD, optical) are checked before internal disks (waiting up to 10 s for USB storage), so an ISO stored in an internal `Downloads` folder does not shadow the USB stick.
- Releases from **20261213** onward work with **Ventoy 1.1.19**.

<details>
<summary>Technical details (Ventoy & initrd handling)</summary>

The ISO also boots as a file on a multiboot stick. In Ventoy's normal mode pc-init looks for our ISO
(volume label `LINEAGE_PC`) at the root and one folder down of every partition, loop-mounts it and
boots the folder inside. Loaders that boot ISOs through `boot/grub/loopback.cfg` (Ventoy's GRUB2 mode,
Super GRUB2 and the like) pass `iso-scan/filename=${iso_path}` instead, naming the file directly.

A live boot looks at removable disks (USB, SD, optical) first, and at the computer's own disks only when none of
them holds the ISO. While a USB storage interface has no disk below it yet (usb-storage scans a new stick a second
after it appears), pc-init waits for it, up to 10 seconds. Before this, a copy of the ISO kept on the internal disk
(a Downloads folder) could be found before the Ventoy stick had attached, the live system ran from that disk and the
installer kept the whole disk out of reach (#597).

Ventoy 1.1.19 takes a kernel whose version text holds `android.google` (our clang's URL) for Android-x86 and runs
`sed -i` on `/init` to add a line after its first one. That broke a binary `/init` (`/init: not found`, `sh` exits
127, in normal and GRUB2 mode). The initrd's `/init` is now a one-line script (`#!/pc-init`) and the static binary
is `/pc-init`, so the added line does no harm. Releases before 20261213 do not boot from Ventoy 1.1.19.

</details>

## Layout of an install

```
<partition>/lineage/
    kernel            bzImage
    initrd.img        CPU microcode cpio, then pc-init (gzip'd cpio)
    system.img        or system/ (the image's files extracted)
    system.old.img    previous system after an update (or system.old/)
    data.img          or userdata/ (created on first boot); encrypted only if asked at install (see Data encryption)
    install-<id>.id   written by the installer; GRUB and pc-init find the folder by it
    misc.img          the bootloader message (1 MB, made by pc-init): how Erase all data reaches pc-init
                      (see Factory reset)
    addons/           add-on images laid over the system (see Google services)
    patches/          patch images for one build, written by System updates
    metadata/pc-logs/ logs of the last three boots: boot-1 is the latest (kernel.txt, logcat.txt,
                      media.txt with the video decoders' lines);
                      after a kernel panic, the crashed boot's pstore/ holds its last kernel messages
                      (efi_pstore is on; the next boot copies it and frees the firmware's variables);
                      acpi/ holds the firmware's DSDT, SSDTs and NHLT
```

- **UEFI:** installs shim, MokManager, signed GRUB and `.der` key into `EFI/LineageOS/` on the ESP (and `EFI/BOOT/` only if empty or ours).
- **BIOS:** installs GRUB to the MBR/BIOS boot gap and keeps its config in `pc-grub/`.
- **Filesystems:** extracted `system/` / `userdata/` require a Linux filesystem (ext4, f2fs, btrfs); NTFS, exFAT and FAT32 use `system.img`, `data.img` and `metadata.img`.

<details>
<summary>Kernel command line, bootloader & disk detection details</summary>

On UEFI the installer puts shim, MokManager and GRUB in `EFI/LineageOS/` on the ESP (`shimx64.efi`,
`mmx64.efi`, the signed `grubx64.efi` and the `.der` from the ISO), adds a UEFI boot entry for shim, and
fills `EFI/BOOT/` (shim as `BOOTX64.EFI`, GRUB and MokManager beside it) only when it is empty or ours. On BIOS it writes `grub-pc/boot.img` to
the disk's first sector and `grub-pc/core.img` before the first partition (a GPT BIOS boot partition, the GPT
gap or the MBR gap), and keeps GRUB's modules and menu in `pc-grub/` on the install's partition. Every menu
lists every install on the computer plus the other systems it finds (Windows, other Linux).

Kernel command line: `pc.src=<folder>` (default `lineage`), `pc.live=1` (data in RAM),
`pc.persist=1` with `pc.live=1` (data in `LineageOS/userdata.img` on the stick, see below), `pc.addons=0` with
`pc.live=1` (leave out the add-on zips of `lineage-pc-addons/`, see [Google apps in the live session](Apps-ARM-and-Google-Services#google-services)),
`pc.previous=1` (boot the previous system), `pc.apex_reset=1` (remove the decompressed APEXes once), `pc.ksu=0`
(start without KernelSU, which is otherwise loaded before Android starts unless Settings > System > KernelSU is off;
`pc.ksu=1` loads it even then, see [Root access](Security-and-Root#root-access)), `pc.id=<id>` (only a folder holding `install-<id>.id`; the
live ISO uses `pc.id=live`, so a USB stick and an installed system never boot each other; a live boot also
requires the folder's `kernel` to be the running one, read from the bzImage's version text, so an older live ISO kept on an
internal disk is skipped and the stick that was booted is used, #290 #410), plus `androidboot.hardware=pc` and
`firmware_class.path=/vendor/firmware`, `printk.devkmsg=on` (init and apexd lines are not rate limited). The system image or folder must live on a Linux file system
(ext4, f2fs, btrfs) when extracted; on NTFS/exFAT/FAT32 use `system.img` and `data.img`. There `/metadata` is
`metadata.img` too (64 MB ext4, #410): those file systems keep no owners or SELinux labels, and Android's init needs both
there. The installer makes it, and pc-init makes it on the first boot of an install without one (from
`persist/metadata.pcx` in the initrd; when that fails, `/metadata` is RAM for that boot). `metadata/pc-logs` and
`metadata/pc-firmware` stay in the folder, bound into it, and `metadata/pc-encrypt` is copied in.

pc-init looks for the folder on every disk 60 times, a second apart. When no disk holds it, the last lines
before "install folder not found on any disk" list what the kernel found: each disk (`disk sda: internal disk
<model>, <size>`, a stick shows as `USB stick`), each USB device that is not a hub (`USB device 2-1.2:
<vendor>:<product> <name>`, with `, storage, driver usb-storage` or `, storage, no driver` for a mass storage
device) and the number of USB buses. So a photo of that screen tells a stick the kernel never saw from one it
saw only as a USB device (#574).

A USB stick that answers "medium not present" after the firmware booted from it (the kernel attaches it as a
removable disk with no size, `[sdb] Media removed, stopped polling`, and every mount gets ENOMEDIUM) is woken
during the scan: after 5 seconds pc-init sends it START STOP UNIT with start and load, after 15 it turns the
stick's USB port off for 2 seconds and on again through the port's `disable` attribute, as pulling the stick out
and plugging it back would. Each step runs once and only on removable SCSI disks with no size. The lines
`disk sdb, no medium, test unit ready: status 0x02, host 0x00, sense 2/3a/00` say what such a disk answered,
and the halt screen repeats them (#574).

</details>

### Persistent live USB

The GRUB entry **LineageOS (persistent: keep data on the USB stick)** keeps apps, settings and files on the
stick instead of RAM. The first boot asks the size in GB on the screen (Enter, or 60 seconds without an
answer, takes the default: 8 GB or what fits) and creates `LineageOS/userdata.img` on the partition that
holds the ISO: Ventoy's exFAT, or the stick Rufus made in ISO mode (FAT32 holds at most 4 GB). The next
boots mount it again without asking. `LineageOS/misc.img` beside it holds the bootloader message, so Erase all data
works on the stick too (see [Factory reset](#factory-reset)). `pc-init` writes a small empty ext4 from the initrd (`build_iso.py`
keeps only its non-zero blocks), grows the file and then the file system online. A stick written as a disk
image (iso9660, DD mode) has no writable partition: that boot keeps the data in RAM and says so.

## First-run setup

On the first boot of an installed system (skipped on the live USB), a desktop setup wizard guides you through:
**Welcome** → **Accessibility** (`Ctrl+Alt+Z`) → **Keyboard** → **Network** → **Google apps** (optional add-on) → **Time zone & hardware clock** (Windows dual-boot option) → **Your name** → **Restore** → **Screen lock** → **Taskbar layout** → **Appearance** → **Privacy** → **Ready**.

- Settings changed in the live session (language, time zone, keyboard layout, dark mode, saved Wi-Fi) can be carried over by the installer.
- Adding additional users runs a shorter user-only wizard.

<details>
<summary>Technical details (SetupWizard pages, GMS flow & live carryover)</summary>

The first start of an installed system runs a setup in the style of GNOME's initial setup, for a PC screen
(keyboard and mouse first, touch too), light or dark with the system. It is `pc.PcSetupActivity` in
[SetupWizard](https://github.com/mateusseiboth/android_packages_apps_SetupWizard), a Compose window with a hero
panel, step marks and Back, Skip and Next (Alt+Left and Alt+Right work anywhere). Pages in order (`PcPage`):

1. **Welcome**: the language (searchable).
2. **Accessibility**: Ctrl+Alt+Z runs the accessibility shortcut (`KeyGestureController`), once a feature is set for
   it, and a button opens the accessibility settings. It comes right after the language, so someone who needs it finds
   it before anything else.
3. **Keyboard**: the layout of the physical keyboard (Japanese OADG109A included) with a field to try it.
4. **Network**: Wi-Fi networks and the password; a cable counts as connected; Skip when offline; saved networks join
   with no password.
5. **Google apps**: installs the `google-apps` add-on through System updates (download, apply, restart), or says it
   can be added later in System updates > Add-ons. Only shown when the Google apps are not in and not waiting for the
   restart.
6. **Time zone and clock**: time zone search, the 24-hour switch and **Hardware clock in local time** for a dual boot
   with Windows (the property `persist.sys.pc.rtc_local` of "Dual boot with Windows: the hardware clock", the same
   switch as in Settings).
7. **Your name**: the user's name, the one the login screen shows. With Google apps it also shows the Google
   account, with the button that opens the add-account flow of Google Play services.
8. **Restore apps and data**: from a backup (the page says so when no backup app is installed).
9. **Screen lock**: none, a PIN or a password.
10. **Taskbar**: single bar, two bars or classic with live previews; writes `pc_single_bar` and `pc_classic_bar` as
   Settings > System > Taskbar does, when the page is left.
11. **Appearance**: light, dark or automatic (UiModeManager) and an accent color (the preset Wallpaper & style stores
   in `theme_customization_overlay_packages`), applied at once.
12. **Privacy**: location (with Google Location Accuracy when Google apps are in, microG's online location service
   on microG) and diagnostics, the same consents the classic pages wrote.
13. **Ready**: summary and Start.

The LineageOS pages that still make sense on a PC (device specific pages and biometrics) sit between the two pieces,
after Your name; SIM, recovery update, navigation, theme and the old Location and Features pages are not in the PC
script (`raw/pc_wizard_script.xml`). The setup leaves three-button navigation as it is (LineageOS's setup turned
gestures on as it started); gestures are used only when the person picks them in Settings.

- **People added later** (on the login screen or in Settings > Users) get the PC setup too, with only the pages that
  belong to the person: Welcome, Accessibility, Keyboard, Your name, Restore, Screen lock, Taskbar, Appearance, Privacy
  and Ready (`raw/pc_wizard_script_user.xml`). The network, the Google apps, the time zone and the hardware clock
  belong to the whole PC, and the first person already chose them.
- **With Google apps** (the add-on put in by the installer, or an install of the former Google apps edition): Google's
  own setup runs first (welcome, network, account), unchanged. Its script (`raw/wizard_script.xml`) then hands over to
  the PC setup (`pc_phase=gms`: Accessibility, Keyboard, Time zone, Your name, Taskbar, Appearance, Privacy and Ready,
  without the pages Google already showed), whose Ready page sets `device_provisioned` and `user_setup_complete` (what the old Finish
  page did) and goes on to Google's exit step.
- **Live session** (`pc.live=1` on the kernel command line): the setup never shows. At every start SetupWizard sets the
  provisioning flags, turns off its own and Google's setup screens and goes to the launcher; language is the build's
  default and the time zone stays as it is. A Google account can be added later in Settings.
- **Settings carried from the live session**: if the installer wrote `/data/misc/pc-setup/carry.conf` into the
  installed system (UTF-8 `key=value` lines: `time_zone`, `locales`, `keyboard_layouts`, `night_mode` 0 auto, 1 no, 2 yes,
  `time_24h` 0 or 1, `source=live`), SetupWizard applies it when it starts, shows "Kept from your live session" on
  the matching pages and deletes the file; bad lines are ignored. The folder belongs to uid system (`0770`) and has the
  label `pc_setup_data_file` (`sepolicy/private/pc_setup.te`). Wi-Fi networks come with the copied saved networks
  and show as saved on the Network page.

</details>

## First start message

The first boot (or first boot after an update) unpacks compressed APEX packages and compiles ART before the boot animation starts. `pc-prepare` displays a progress screen with kernel log output during that wait.

- **Automatic recovery:** if two consecutive boots fail to finish, `pc-init` automatically clears `/data/apex/decompressed` on the next start.
- **Manual reset:** add `pc.apex_reset=1` to the GRUB `linux` line (press `e` in GRUB, then `Ctrl+X`).

<details>
<summary>Technical details (<code>pc-prepare</code> & APEX recovery)</summary>

A first start (new user data, the live ISO, or the first boot after an update) takes a while before
SurfaceFlinger runs and the boot log starts: the system unpacks the compressed APEXes (`apexd`, awaited at
`post-fs-data` in `init.rc`) and compiles ART. `pc-init` covers that gap from the initrd, before Android's init, with
the system's own **`pc-prepare`** (`bootlog/pc_prepare.cpp`): the capybara with a ring turning around it, "Preparing
the system", the stage, a bar and the last lines of the kernel's log, where Android's init and apexd write too. In
English, Portuguese or Spanish (the update's language after an update, English otherwise).

- It is a static program, and draws straight on the graphics cards (DRM dumb buffers), on every connected output.
  The card changes under it: the driver (a module) unplugs the firmware's screen (simpledrm), and `pc-prepare` opens
  the new card and goes on.
- The compositor needs to be the card's master. `pc-prepare` is master only while a call needs it, stops for good
  when init starts the compositor (it reads that in the kernel's log) and only writes to its buffers from then on,
  until the boot animation starts. drm_hwcomposer also tries again for a moment if the card is busy.
- The picture (`bootlog/prepare_scene.*`) has no Android or DRM in it. Its images and texts come from
  `bootlog/prepare/make_assets.py`; run it after changing a text.
- `pc.prepare=1` on the kernel's command line (edit the GRUB entry with `e`) shows it on any boot, to look at it.
- Without the program in the system, or when it cannot draw, `pc-init` writes the same message as text on
  `/dev/tty0`, after putting the console back in text mode: the update screen leaves it in graphics mode, where it
  draws nothing (this is why the screen was black after an update).

After the first start, the system's compressed APEXes sit decompressed in `/data/apex/decompressed`. When
the system build changes (a staged update, the installer, a new `system.img`), `pc-init` notes the build in
`/data/.pc-apex-build` and removes those files before Android starts, so apexd decompresses the new ones;
without it a PC stopped at "Starting Android" on every boot after an update.

A power cut can damage those files while the build stays the same, and the system then loops before the
screen (init kills the services, `sys.init.updatable_crashing=1`, again and again). `pc-init` counts the boots
of an installed system in `/data/.pc-boot-attempts`; an init action on `sys.boot_completed=1` (`init.pc.rc`)
removes the file once a boot really finished. When two boots in a row never finished, the next one logs
`two starts did not finish: decompressed APEXes removed`, removes `/data/apex/decompressed` (updated APEXes
in `/data/apex/active` stay) and starts. A slow first start is not affected, as it finishes and clears the
count. The same cleanup can be forced once: in GRUB press `e` on the Lineage entry, add `pc.apex_reset=1` at
the end of the `linux` line and press Ctrl+X. The live ISO never counts or cleans.

Not covered: the seconds before it (GRUB loading the kernel and initrd, finding the install folder and
mounting the system). The update screen has its own picture.

</details>

## Login screen options

Configure the multi-user login screen in **Settings > System > Login screen** (all off by default):

| Option | Setting (`Settings.Global`) | Effect |
|---|---|---|
| Hide "Use as guest" | `pc_login_hide_guest` | Removes the guest sign-in option |
| Hide "Add user" | `pc_login_hide_add_user` | Hides the add-user button |
| Default user | `pc_login_default_user` | Selects a full user as the default |
| Go straight to default user | `pc_login_straight` | Skips user cards and opens that user's lock prompt (or signs straight in if unlocked) |

<details>
<summary>Implementation notes (#313)</summary>

**Login screen options** (Settings > System > Login screen, #313): hide "Use as guest" (`pc_login_hide_guest`) and
"Add user" (`pc_login_hide_add_user`), pick a default user (`pc_login_default_user`, one of the full users,
cleared when that user is removed) and go straight to it (`pc_login_straight`, only with a default user). All
four are `Settings.Global`, because PcLogin runs as the headless system user and Settings writes as the person's
own user. With "straight" on, the login screen skips the cards and opens the default user's PIN, password or
pattern panel; the first visit after boot signs a user without a lock in with no click. "Other users" on the panel
shows the cards, so it never locks anyone out. Defaults: everything off and no default user, the screen as before.
PcLogin follows the keys live (a content observer) when it is showing, and reads them at its next start otherwise.

</details>

## Factory reset

**Settings > System > Reset options > Erase all data** wipes user data cleanly on the next boot even without a recovery partition.

- **Erased:** `data.img` / `userdata/` and `/metadata` (except `pc-logs`, `pc-firmware` and `pc-encrypt`).
- **Kept:** system image, `system.old`, add-ons, patches, boot logs, install ID, GRUB menu and encryption opt-in.

<details>
<summary>Technical details (<code>misc.img</code>, wiping behavior & SELinux)</summary>

**Settings > System > Reset options > Erase all data** works although there is no recovery and no misc partition
(#531). On a phone the button makes system_server ask uncrypt to write the bootloader message (BCB, the first 2 KB of
the misc partition: `boot-recovery` with `--wipe_data`), then restarts into recovery, which formats `/data` and
`/metadata`. Here uncrypt found no `/misc` in the fstab, system_server stopped at "rebootRecoveryWithCommand failed to
setup BCB", and nothing happened.

- **The message.** `misc.img` (1 MB) in the install folder is the misc partition. pc-init makes it on any boot that
  finds none, attaches it to a loop device that stays after Android starts, and makes `/dev/block/pc-misc` for it
  (`rootdir/fstab.pc` has the `/misc` line, `sepolicy/vendor/file_contexts` labels the node `misc_block_device`). So
  uncrypt, init and vold write the message as on any Android device: they all find misc through the fstab's `/misc`
  line. The name is our own, not `by-name/misc`, which ueventd gives a GPT partition called `misc` on a boot device
  (a phone's disk, an Android-x86 install): the message never lands on another system's partition, and pc-init
  replaces whatever has the name before Android starts. A persistent live stick keeps it in
  `LineageOS/misc.img`, next to `userdata.img`; the live ISO in RAM, where the restart alone starts a new session.
- **The wipe.** On the next boot pc-init reads the message before anything mounts the data. With `--wipe_data` (or
  `--wipe_ab`) it does what recovery would: `data.img` (or the persistent stick's `userdata.img`) is formatted in
  place with the empty ext4 of `persist/userdata.pcx` (verity and encrypt, like the installer's), after freeing all
  its old blocks, and grows back to the file's size once mounted (pc-init grows `data.img` on every boot, as it does
  the stick's `userdata.img`, so a resize that failed is tried again on the next one); a `userdata/` folder is
  emptied; `metadata.img` is made again from `persist/metadata.pcx`, and a `metadata/` folder loses everything except
  `pc-logs`, `pc-firmware` and `pc-encrypt`. The system, `system.old`, the add-ons, the patches, the boot logs, the
  install id and the startup menu stay. Encrypted data needs no keys to go: the new data is encrypted again on its
  first start when the install asked for it (`pc-encrypt`, see [Data encryption](Security-and-Root#data-encryption)). `--shutdown_after` powers the PC off
  at the end, as recovery would.
- **The old blocks.** On ext4, btrfs and f2fs pc-init punches holes over the whole file, as recovery discards a
  partition. FAT, exFAT and NTFS punch no holes, so there the file is cut to nothing and grown back to its size, as the
  installer makes a new `data.img`: exFAT and NTFS read the new room as zeros without writing it (fast), FAT writes the
  zeros itself (as slow as making the file; the screen says to wait). Nothing of the old data can then be read through
  the file. The freed clusters keep their old bytes on the disk until something reuses them, as with any deleted file,
  so unencrypted data on those disks is not erased against disk recovery tools. The size to keep is noted in the
  message first (`--pc_data_size=`), so a power cut between the cut and the growth leaves no smaller `data.img`.
- **Then** the message is cleared and the system starts as new, into the first-run setup. Before erasing anything
  pc-init writes the request back to `misc.img` in its own words, and erases nothing when that write fails, so a
  `misc.img` that takes no writes can never repeat the wipe. The request goes once the new data is mounted and before
  Android starts on it: a power cut during the wipe makes the next boot start it again, and data Android has used is
  never erased by the same request. When only `/metadata` could not be erased (no room for the new `metadata.img`, a
  file that will not go on exFAT or NTFS), the message keeps that step alone, `--pc_metadata_tries=N`, and the next
  boots erase `/metadata` again, three tries in all, without touching the new data. When the data itself could not be
  erased and the old data still mounts, `/metadata` is kept, the request goes and Android starts as before.
- **Other messages** are logged and cleared, and nothing is erased: `adb reboot recovery`, `adb reboot bootloader`,
  a quiescent reboot, and `--prompt_and_wipe_data` (RescueParty's last step, or a failed encryption setup), for which
  recovery would first ask the person.

- **A request waits for the next boot, however late.** When the PC goes off after the button wrote the message but
  before it restarted (a power cut, a forced power off), the wipe runs on the next boot, even days later.
- **The label.** pc-init makes the node before SELinux is loaded, so it starts without a label; init's recursive
  restorecon of `/dev/block` (`SelinuxRestoreContext`, second stage, before ueventd and any service) gives it
  `misc_block_device` from `sepolicy/vendor/file_contexts`, the type uncrypt and init may write. On a running system
  `ls -Z /dev/block/pc-misc` shows it.

Every step is in the kernel log of that boot (`metadata/pc-logs/boot-1/kernel.txt`, the `pc-init:` lines with
"bootloader message" and "factory reset"). The installer removes `misc.img` when it writes new data, so a request
left by the system it replaces never reaches the new data, and on uninstall.

</details>

## Dual boot with Windows: the hardware clock

Windows stores the PC hardware clock (RTC) in local time while Android/Linux default to UTC.
Enable **Settings > System > Date & time > Hardware clock in local time** (also offered during First-run setup, or via `androidboot.pc.rtc_local=1` on the kernel command line) so both systems agree on the time.

<details>
<summary>Technical details (<code>SystemClockTime</code> & limits)</summary>

Windows keeps the PC's hardware clock (the RTC) in local time; Android, like Linux, keeps it in UTC. On a PC that
also starts Windows the clock is then off by the time zone after switching systems (#252). **Settings > System >
Date & time > Hardware clock in local time** (off by default) makes Android keep the RTC in local time too, like
`timedatectl set-local-rtc 1` on Linux. It is the property `persist.sys.pc.rtc_local` (`1`/`0`); until the switch
is touched, `androidboot.pc.rtc_local=1` on the kernel command line (the startup menu's kernel options) turns it
on, so it can be set before the first start. The first-run setup's "Time zone and clock" page has the same switch.

Both directions live in system_server (`SystemClockTime`, `services/core/jni/com_android_server_SystemClockTime.cpp`
in frameworks/base pc), which already owns `/dev/rtc0`, the right to set the clock and the time zone:

- Boot, in this order: the kernel (`CONFIG_RTC_HCTOSYS`) sets the clock from the RTC as UTC; init.rc's `sysclktz 0`
  keeps the kernel's time zone at UTC (no kernel "warp"); `post-fs-data` loads the persistent properties (the
  setting and `persist.sys.timezone`) and apexd mounts the time zone data; then system_server starts, and
  AlarmManagerService's start (`SystemClockTime.initializeIfRequired`) reads the RTC again as local time in that
  zone (DST decided by the zone for that date) and moves the clock by the offset. Only while the clock still
  matches the RTC read as UTC, so a system_server restart or a clock already set from the network is left alone.
  Daemons that start before system_server see the uncorrected time for those seconds.
- Writing: every time Android sets the clock (network time, the person) the RTC gets local time, and at every
  shutdown and restart from the power menu (`ShutdownThread`) the RTC is written once more in the current mode.
  That carries a change of the switch, of the time zone and of DST to the next start, in Android or in Windows.
  The kernel's own 11-minute RTC update (`CONFIG_RTC_SYSTOHC`) only runs for NTP through `adjtimex`, which
  Android does not use.

Limits: after a power cut, a forced power-off or `adb reboot` right after changing the switch or the time zone,
the next start reads the RTC in the old mode; and a DST change while the PC was off moves the clock by an hour.
Network time corrects both as soon as the PC is online (Windows has the same DST limit).

</details>

## Dual boot with Windows: restart to Windows

On dual-boot installs where GRUB lists Windows and can write `grubenv` (UEFI ESP, or BIOS ext4/vfat), the power menu and Quick Settings include a **Restart to Windows** button that boots Windows once and returns to LineageOS on subsequent starts.

<details>
<summary>Technical details (<code>ro.boot.pc.windows</code> & <code>SET_NEXT_BOOT</code>)</summary>

**Restart to Windows** restarts the PC and starts Windows once; the starts after that go back to the usual entry of
the startup menu. It works where the startup menu shows a Windows entry and its GRUB can write `grubenv` (ESP on
UEFI; ext4/vfat for BIOS). pc-installd then puts `androidboot.pc.windows=<entry id>` on the LineageOS entries, so
`ro.boot.pc.windows` tells the power menu and Settings that the item can show; the item opens System updates'
`RestartToWindowsActivity`, which asks, sets GRUB's `next_entry` (`SET_NEXT_BOOT`) and restarts. Details in the
PcInstaller README, "Restart to Windows". The power menu has the item in both of its places, the quick settings
inline power menu and the power key's menu (`GlobalActionsDialogLite`), shown only while `ro.boot.pc.windows` is set
(frameworks/base `pc`); the startup menu page's "Restart to this system" does the same for any entry.

</details>

## Trying it in a VM

`iso/run_vm.sh` boots `out/lineage-pc.iso` in QEMU/KVM like a PC: UEFI firmware, the GRUB menu, the
live system, a `virtio-vga-gl` screen (virgl) at 1920x1080 in an SDL window, USB keyboard and mouse,
and user networking. Click in the window to use the mouse; Ctrl+Alt+G gives it back.

```sh
device/pc/pc_x86_64/iso/run_vm.sh --direct        # QEMU loads the ISO's kernel itself (no firmware, no GRUB)
device/pc/pc_x86_64/iso/run_vm.sh                 # live, nothing kept
device/pc/pc_x86_64/iso/run_vm.sh --disk          # plus a 64 GB SATA disk (out/vm/disk.qcow2: GPT, EFI partition, ext4)
device/pc/pc_x86_64/iso/run_vm.sh --disk --no-iso # the installed system
device/pc/pc_x86_64/iso/run_vm.sh --res 1366x768 --bios
device/pc/pc_x86_64/iso/run_vm.sh --tablet        # QEMU usb-tablet: absolute coordinates, as a touch screen
device/pc/pc_x86_64/iso/run_vm.sh --virtio-tablet # virtio-tablet-pci: absolute coordinates, as a touch screen
```

- **VMware:** enable **Accelerate 3D graphics** (`vmwgfx` + Mesa `svga`).
- **VirtualBox:** select **VMSVGA** and enable **3D acceleration**.
- **Hyper-V:** Gen 1 & Gen 2 supported (runs via software graphics `llvmpipe`; Gen 2 needs Secure Boot off or Microsoft UEFI CA).

<details>
<summary>Input devices, mouse capture & VM driver notes</summary>

The mouse is relative (`usb-mouse`) unless `--tablet` or `--virtio-tablet` starts QEMU with its
absolute pointing device instead. Both tablets are touch screens here (`touch/idc/QEMU_Tablet.idc`,
our frameworks/native fork, 4bcd92a7d8): a click is a touch down at the pointer's absolute position, a drag moves
it, and a release lifts it. Android draws no cursor for a touch screen, so these two options pass
`show-cursor=on` to QEMU's display; without it a tablet is blind clicking (QEMU 10 dropped the old
`-show-cursor` option, use the display suboption). VMware's VMMouse is the same kind of absolute device without
`BTN_TOUCH`; `pc-drivers.sh` switches it back to plain PS/2 at boot, so VMware hands over a relative
mouse with the VM's default settings (click into the window to capture it, Ctrl+Alt releases it). On VMware,
turn on "Accelerate 3D graphics": vmwgfx and Mesa's svga driver show the desktop with the RGBA
fixes in `kernel/patches/0004`, `0005` and external/mesa3d 879d8ce29. VirtualBox needs VMSVGA with 3D acceleration. QEMU's virtio-gpu does not come back from suspend:
the VM has no S3/S4, and Android keeps the screen on when it finds the CPU's hypervisor flag.

</details>
