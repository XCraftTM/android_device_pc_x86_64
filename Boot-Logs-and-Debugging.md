Boot animation, live `pc-bootlog`, collecting boot and kernel panic logs (including from a live USB stick), debugging over network `adb`, and diagnosing suspend/resume issues with wakeup reasons and `pm_trace`.

**Contents**

- [Boot animation](#boot-animation)
- [Boot log](#boot-log)
- [Logs and panics](#logs-and-panics)
- [Debugging a real PC](#debugging-a-real-pc)
- [Wakeup reasons and sleep trace](#wakeup-reasons-and-sleep-trace)

---

## Boot animation

The default boot screen plays CapivaOS's boot animation (`bootanimation/bootanimation.zip`) with the system name, boot timer, stage label and progress bar (hide overlay with `persist.sys.pc.bootprogress=0`).

<details>
<summary>Technical details (replacing the zip, <code>pc-bootlog</code> playback & host preview)</summary>

The boot animation is CapivaOS's, `bootanimation/bootanimation.zip` (the default from the 2026-12-29 OTA; before it,
the live log below was). `device.mk` copies it to `/product/media/capivaos-bootanimation.zip` and sets
`ro.product.bootanim.file=capivaos-bootanimation.zip` in the product's properties: `pc-bootlog` and the stock
`/system/bin/bootanimation` look for `/product/media/<ro.product.bootanim.file>` before anything else
(frameworks/base `BootAnimation.cpp`), so LineageOS's `bootanimation.zip` (`vendor/lineage/bootanimation`) stays
installed but no longer shows. LineageOS's own switch, `TARGET_BOOTANIMATION`, is not used: its genrule copies the
file without depending on it, so a new zip under the same name would not reach an incremental build.

- The file is guarded with `$(wildcard)`: without it the build goes on and LineageOS's animation shows.
- To replace it, copy the new zip over `bootanimation/bootanimation.zip` (see `bootanimation/README.md`). Its entries
  must be stored, not compressed (`zip -0`), with `desc.txt` at the top.
- `pc-bootlog` (the `bootanim` service, see "Boot log") plays it itself, with the boot log's top line (the system's
  name on the left, the time since boot and the current stage on the right) and a thin progress bar under the logo,
  both driven by the `boot_progress_*` events of the live log. They fade in after the first second.
  `persist.sys.pc.bootprogress=0` leaves them out (plain animation); a switch in Settings can come later.
- Playing (`bootlog/bootanim_*`): `desc.txt` and each part's `trim.txt` read as the stock animation reads them
  (`p`/`c`/`f` parts, count 0 loops until the boot ends, pause, background color per part), frames in name order,
  the animation at its own size in the middle of the screen with the part's color around it. A thread decodes the
  frames with libpng a few ahead of time (at most 4 in memory, about 3 MB each for this file); a machine too slow
  for 30 fps skips frames and keeps the timing. The screen is drawn on the CPU, and only what changed (the frame,
  the top line and the bar) is drawn again. When the zip cannot be read, or nothing can be drawn, the stock
  `/system/bin/bootanimation` plays instead, as before. `sys.powerctl` set (shutdown) also hands over to it.
- `adb shell /system_ext/bin/pc-bootlog --test-animation` plays it for 15 s over the running system.
- Host preview: `bootlog/host_preview.sh` builds `bootlog/host_preview.cpp` with g++ (libX11, libpng, zlib) and plays
  the zip in an X11 window with the same model, drawing and decoder, while a made-up log walks the boot stages in
  25 s. `--size 1920x1080`, `--lang pt|en`, `--no-progress`, `--loop`; it is not part of the Android build.

</details>

## Boot log

Enable **Settings > System > Boot log** (off by default, or add `androidboot.pc.bootlog=1` in GRUB) to replace the boot animation with a live colored `logcat` terminal. Boot logs are saved to disk in both modes.

<details>
<summary>Technical details (<code>pc-bootlog</code> service, fonts & host tests)</summary>

`pc-bootlog` is the boot animation program, with two modes: the animation (default, see "Boot animation") and the
log. The log is off by default. Turned on, the boot animation is a terminal showing the live log (`logcat -b all`: kernel, main, system, events),
colored by priority, with the time since boot, the current stage, a progress bar driven by the
`boot_progress_*` events and the logo in the corner. It is the native version of the boot log of the
[HY300 projector build](https://github.com/mateusseiboth/hy300-rk3566/tree/main/android/bootlog), with the same
log model, stages and look: C++ drawing on the CPU into a SurfaceFlinger layer, so the log shows as soon
as SurfaceFlinger is up, with no Java VM competing with zygote.

- `bootlog/pc-bootlog.rc` overrides frameworks/base's `bootanim` service with `/system_ext/bin/pc-bootlog`.
  SurfaceFlinger starts that service with `ctl.start` after setting `service.bootanim.exit=0`, and
  WindowManager sets the property to 1 and waits for the service to stop before turning the screen on;
  nothing else changes. The override lives on system_ext because init refuses a vendor file overriding a
  system service.
- It runs as user `graphics` with the `log` group (logd hands every buffer to that group; no root) in the
  `bootanim` domain: `sepolicy/private` (system_ext private policy) labels the binary `bootanim_exec`,
  lets the domain read the log (`read_logd`) and run the stock animation.
- The drawing runs in a child process. When it cannot draw (no display, no font, no surface) or dies
  before the boot asked the animation to leave, the service process runs the stock
  `/system/bin/bootanimation` in its place, keeping the pid WindowManager watches.
- It leaves when `service.bootanim.exit` goes from 0 to 1 or when `boot_progress_enable_screen` shows up
  in the log; it never holds the boot. A 10-minute guard hands over to the stock animation.
- Text: DroidSansMono glyph strips with ASCII and Latin-1 (`bootlog/font/`, made on the host by
  `font/make_font.py`), 12x22 or 17x32 at an integer scale, picked for about 48 rows on the short side
  of the screen, or larger on a dense display. 1080p shows a 158x45 terminal. The log and the stage
  names are decoded as UTF-8, so Portuguese keeps its accents; characters outside Latin-1 show as `?`.
  Stage names in Brazilian Portuguese or English, from `persist.sys.locale` (`ro.product.locale`
  before the user picks one).
- Logo: `bootlog/logo.png`, scaled once at boot to a fifth of the short side; the terminal's purple and
  orange come from it.
- Settings > System > **Boot log** (`persist.sys.pc.bootlog`, off unless `1`) turns it on; off, the animation
  (CapivaOS's, see "Boot animation") plays instead. The kernel command line wins for that boot:
  `androidboot.pc.bootlog=1` shows the log, `androidboot.pc.bootlog=0` shows the animation. The logs of every boot are
  saved either way (`pc_bootlog` in `init.pc.rc`, see "Logs and panics").
- `adb shell /system_ext/bin/pc-bootlog --test` draws for 15 s over the running system.

The model and the drawing (`bootlog_model.*`, `bootlog_render.*`, `bootanim_model.*`) have no Android dependencies:
`bootlog/test_bootlog.py` builds their gtest suite with the host compiler, using the tree's
`external/googletest` (outside the tree, set `ANDROID_BUILD_TOP`); in the build it is `pc-bootlog-test`.

</details>

## Logs and panics

- **On an installed system:** open **Diagnostics > Logs > Save logs** to export a zip containing the last three boots (`metadata/pc-logs/boot-1..3`: `kernel.txt`, `logcat.txt`, `media.txt`), kernel panic `pstore/`, ACPI tables (`acpi/`) and i915 GPU hang captures.
- **On a live USB:** logs are written to `lineage-pc-logs/` on a writable stick or second FAT32/exFAT USB drive.

To get the logs of a live system that does not boot:

1. Format a second USB stick as FAT32 or exFAT, on a phone, a computer or any device.
2. Plug in both sticks and boot the live system.
3. Let it run for a minute, then power off.
4. Plug the second stick into a phone or a computer and send the `lineage-pc-logs` folder.

<details>
<summary>Technical details (pstore, hang/watchdog dumps, ACPI capture & interactive log partition picker)</summary>

The logs of the last three boots are in `metadata/pc-logs/boot-N/` of the install folder (`pc-init` writes
the kernel log from the start, `logcat -b all` follows from `post-fs-data`), readable from the PC's other
system, so a boot that never reaches the screen is still logged. `media.txt` keeps the video decoders' lines (the
Codec2 service, `pc_vadec`, MediaCodec, mpv) apart, so an app that crashes in a loop and fills `logcat.txt` does not push
them out. They belong to the `system` group, so
**Diagnostics > Logs > Save logs** puts them in its zip (`boots/`), after the next good start. A kernel panic shows
the "pc" screen (`kernel/patches/0007`: the reason in plain words, the function it happened in, the process, the
computer, the last kernel messages in colors and a capybara in ASCII when there is room) and is kept: `efi_pstore` is on, and the next boot copies `/sys/fs/pstore` to the
crashed boot's `pstore/` and deletes it. A driver that hangs in a device suspend or resume callback is logged with its
stack after 60 s and panics, kept in pstore, after 120 s (`CONFIG_DPM_WATCHDOG_WARNING_TIMEOUT` and `_TIMEOUT`, the
kernel's maximum): the nvme driver gives up on a command an SSD ignores in suspend after its own 60 s admin timeout and
the sleep goes on, which a 60 s panic cut short (Samsung PM9B1, #351). A module that ueventd has been loading for
10 s without an answer holds the coldboot until apexd-bootstrap gives up and the PC restarts (amdgpu on a Lenovo
E41-25, #435), and this kernel has no hung task detector: `pc-init`, which copies the kernel log, then writes once per
boot the kernel stack of every ueventd thread (where each `finit_module` waits), SysRq `w` (the tasks blocked in D
state) and SysRq `l` (what each CPU runs) into `kernel.txt`. On the live ISO the logs go to a folder on the stick's partition.
`pc-bootlog.sh` also copies the firmware's ACPI tables that describe the devices (the DSDT and every SSDT, dynamic ones
as `dynamic_ssdtN.dat`, and the NHLT, `nhlt.dat`, which says on which PDM controller an Intel DSP's digital microphones are,
#597) to `metadata/pc-logs/acpi/` at each start, named as `acpidump -b` names them (`dsdt.dat`,
`ssdt1.dat`), so `iasl -d` decompiles them; Diagnostics puts them in its zip unchanged (`acpi/`). Only root can read
`/sys/firmware/acpi/tables`, and other tables are left out (MSDM holds a Windows key). A sleep that hangs is traced
with the sleep trace (see [Wakeup reasons and sleep trace](#wakeup-reasons-and-sleep-trace)).

i915 keeps what it captured at the last GPU hang in `/sys/class/drm/cardN/error` (the engine, and the process
and pid behind the `GPU HANG` line of the kernel log). The kernel makes that file readable by root only, so `ueventd.rc`
gives it to the group `system` (0440), and Diagnostics puts it in its zip as `gpu-error-cardN.txt` when it holds a
capture (#387).

A live ISO written as is (a raw copy, from a phone for example) is read-only, so it cannot hold its own
logs. When `pc-init` cannot remount the stick read-write, it looks for **another removable disk** (USB stick or
SD card, any disk other than the one holding the ISO) with a FAT32 or exFAT partition, waits up to 5 seconds for
USB to show up, mounts the first one it finds and keeps the same `lineage-pc-logs` folder there: `boot-1` to
`boot-3` with `kernel.txt`, the logcat files and `boot_id`, flushed every second for the first minute and every 10 seconds after it (a hard disk waits behind each flush), so a boot loop or a hard
power-off keeps them. It also writes a `README.txt` in the folder. With no such disk after 2 seconds, the console asks where to save the logs. The menu lists every partition
the logs can go to, internal disks included (FAT32, exFAT, ext4, NTFS), each as the kind of disk (USB stick,
SD card, internal disk and its model), size, file system and partition label. The first entry, **Do not save the
logs**, is the default: arrow keys and Enter, or a number key, pick an entry, and with no key for 15 seconds
(shown on screen, restarted by each key) the boot goes on without saving. Every key and the timeout beep on the
PC speaker. The chosen partition gets the `lineage-pc-logs` folder at its root and nothing else is touched; it is
mounted as it is, with no check and no format (an ext4 partition with an unfinished journal is not listed).
The kernel has VFAT and exFAT built in (`kernel/pc.config`).

</details>

## Debugging a real PC

Most PCs have no serial port, so the GRUB entry **LineageOS (debug: adb over network)** turns adb on over
TCP 5555 from boot (`androidboot.pc.adb=1`, handled in `rootdir/init.pc.rc`), without opening Settings.
Every installed system has its own adb entry, "LineageOS (<place>), debug: adb over network", in its "more options" submenu of the startup menu; otherwise press `e` on an entry and add `androidboot.pc.adb=1` to the `linux` line.
Then, from another computer on the same network:

```
adb connect <PC address>:5555
adb logcat
```

The first connection shows the usual prompt on the PC's screen to allow the computer's key.

## Wakeup reasons and sleep trace

- **Wakeup reasons:** check what woke or aborted sleep in `dumpsys suspend_control_internal`, batterystats or `/sys/kernel/wakeup_reasons/last_resume_reason`.
- **Sleep trace (for suspend/resume freezes):** enable **Diagnostics > Logs > Sleep trace** (or `setprop persist.sys.pc.pm_trace true`) before reproducing a freeze, then save logs after rebooting (`boot-2/pm-trace.txt`). **Turn it off afterwards** — while active, `pm_trace` uses the CMOS RTC to store the trace hash, disabling RTC wake alarms and pausing clock tracking during sleep.

<details>
<summary>Technical details (<code>wakeup_reason</code> & <code>pm_trace</code> RTC behavior)</summary>

`kernel/patches/0037-*` makes the kernel log which wakeup source aborted a sleep (`PM: Wakeup pending, aborting suspend`
and `PM: active wakeup source: ...`), the line `woken by no device` never gave.
`kernel/patches/0051-*` (Android Common Kernel's `wakeup_reason`, on with `kernel/config.d/wakeup-reasons.config`) gives
Android's suspend service `/sys/kernel/wakeup_reasons/`: `last_resume_reason` names what ended the last sleep (`<irq> <name>`
for a wakeup IRQ, `-1 acpi_rtc_alarm` or `-1 acpi_power_button` for an S3 wake through an ACPI fixed event,
`Abort: Pending Wakeup Sources: ...` or `Abort: Device ... failed to suspend` for a sleep cut short) and `last_suspend_time`
how long it slept. batterystats and `dumpsys suspend_control_internal` show them (#323, #326).

**Sleep trace** (#326), for a PC that freezes while it goes to sleep or wakes up. Nothing of such a hang reaches the
logs (userspace is frozen first), there is no panic for pstore, and the device suspend watchdog only fires for a driver
callback that never returns. Turned on with **Diagnostics > Logs > Sleep trace** or
`setprop persist.sys.pc.pm_trace true` (SELinux type `pc_sleep_settings_prop`, set by Diagnostics; off when unset),
`pc-wakeup.sh pm_trace` writes `1` to the kernel's `/sys/power/pm_trace` (`CONFIG_PM_TRACE_RTC`): every device suspend
and resume step then writes a hash of the device and of the source line into the CMOS RTC, the one thing a hard reset
keeps, and the boot's log folder gets `pm-trace.on`. On the next boot the kernel reads the RTC back
(`PM:   Magic number: user:file:device`, then `PM:   hash matches drivers/base/power/main.c:<line>` and
`<bus> <device>: hash matches` for built-in devices), and `pc-wakeup.sh` at `sys.boot_completed` writes
`boot-2/pm-trace.txt` (in the Diagnostics zip) and the same lines to logcat as `pc-pm-trace`: whether that boot's last
logged sleep step was `PM: suspend entry` with no `PM: suspend exit` after it (it stopped in that sleep or wake) or
the sleep finished (then the hash is that wake's last step and names no fault; the kernel's own log of that boot
decides when it is there, logcat's copy otherwise), the kernel's lines from
`boot-1/kernel.txt`, and the drivers in `/sys/power/pm_trace_dev_match` (it also covers modules, loaded after the
kernel's own check). The source line tells whether the device was inside its callback (the line of `TRACE_DEVICE`) or had
finished it (the line of `TRACE_RESUME(error)`/`TRACE_SUSPEND(error)`: the hang came after it). Only while the trace was
on: with it off the RTC holds the time, and a time read as a hash matches some device by chance (`msr msr0`,
`acpi SMBUS:00` on a MacBook Pro 11,1).
What it costs, hence off by default (the switch's hint asks to turn it off once the logs are saved): devices suspend
one at a time (`pm_trace` turns async suspend off), so sleep and wake are slower, which can also hide a race; and the
RTC holds the hash instead of the time. No RTC wake alarm can be set against it, so alarms and reminders do not wake
the PC from sleep: the RTC driver refuses to read the time (`-EIO`) once the first device has written its hash, and
`alarmtimer_suspend()` returned that error, which aborted every sleep while Android had an alarm pending
(`alarmtimer.0.auto: PM: failed to suspend: error -5`, last resume reason
`Abort: Device alarmtimer.0.auto failed to suspend: error -5`, never S3). `kernel/patches/0055-*` sets no wake alarm
in that case and lets the sleep go on, and logs once
`alarmtimer: pm_trace holds the RTC, alarms do not wake the system while it is on`. The kernel also
counts no time spent asleep: `kernel/patches/0053-*` stops `rtc_resume()` from reading the hash as a date, which moved
the clock, and `CLOCK_BOOTTIME`, forward by up to decades whenever the hash read as a later date. After each wake
the kernel logs `Possible incorrect RTC due to pm_trace`, and `pc_pm_trace_clock` (`pc-wakeup.sh clock`, started and
stopped with the property) asks for the network time (`cmd network_time_update_service force_refresh`, every 30 s for
10 minutes until there is a network); with automatic date and time on, the time detector sets the clock and Android
writes it back into the RTC (in local time when the RTC keeps local time). Without a network, or with automatic time
off, the clock stays behind by the time spent asleep, and after a shutdown another system on the PC reads a wrong time
from the RTC until it syncs, as does the next boot (its clock comes from the RTC until the network time arrives).

</details>
