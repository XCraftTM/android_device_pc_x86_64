IIO sensors, SD/eMMC storage, keyboards and backlights, touchpads and tablet mode, game controllers (including Xbox Wireless Adapters), module loading and wake-ups, and device-specific hardware notes.

**Contents**

- [Sensors](#sensors)
- [Storage, memory cards and eMMC](#storage-memory-cards-and-emmc)
- [Keyboards, brightness and backlight](#keyboards-brightness-and-backlight)
- [Touchpads, touchscreens and tablet mode](#touchpads-touchscreens-and-tablet-mode)
- [Game controllers](#game-controllers)
- [Slow drivers, module loading and wake-ups](#slow-drivers-module-loading-and-wake-ups)
- [Device-specific hardware notes](#device-specific-hardware-notes)

---

## Sensors

Supports kernel IIO accelerometers (auto-rotate), ambient light sensors (adaptive brightness), gyroscopes, magnetometers, rotation vectors and built-in evdev IMUs (Steam Deck).

- Override a wrong accelerometer orientation via `setprop persist.vendor.pc.sensors.accel_mount_matrix "x1, y1, z1; x2, y2, z2; x3, y3, z3"`.

<details>
<summary>Technical details (<code>sensors/</code> HAL, IIO buffers, Steam Deck IMU & board mount matrices)</summary>

- **Sensors** (`sensors/`, `android.hardware.sensors-service.pc`): the kernel's IIO devices, found by their
  channels. An accelerometer (with the mount matrix) makes Auto-rotate work on tablets and convertibles (WindowManager does not fix the
  rotation of a PC that has an accelerometer; one without keeps the rotation the user chose),
  and a light sensor feeds adaptive brightness (`config_automatic_brightness_available` and a lux curve in
  vendor/pc/ui's framework overlay; Settings offers Adaptive brightness only on a PC with a light sensor, #93).
  A gyroscope (`in_anglvel_*`, rad/s), a magnetometer (`in_magn_*`, gauss converted to microtesla, x100) and a
  rotation vector (`in_rot_quaternion_raw`, a normalized quaternion in x, y, z, w order) are listed when the
  device has them, as on the Surface's HID sensor hub; the gyroscope and magnetometer use the same mount matrix
  as the accelerometer. The HAL only checks that the channel files exist while it enumerates (reading a HID
  sensor that is powered off can block for 5 s each) and reads values once a sensor is activated (#128).
  A PC without them lists no sensors.
  The motion sensors of input devices (`EvdevSensors.cpp`) are listed too: every `/dev/input/event*` with
  `INPUT_PROP_ACCELEROMETER` gets an accelerometer (ABS_X/Y/Z, resolution in counts per g) and a gyroscope
  (ABS_RX/RY/RZ, counts per degree/s), scaled to m/s² and rad/s from the driver's resolution. This is how a Steam
  Deck's IMU (hid-steam's `Steam Deck Motion Sensors`, not an IIO device) reaches Auto-rotate and games (#283). The
  axes are the controller's (x right, y top, z out of the face), the frame Android gives a sensor of the screen
  on that face, so they go in as they are; the display's install orientation (the Deck's portrait panel
  is shown with ROTATION_90) is applied by the display, and Android's sensor frame is that of the rotated screen.
  Only a device built into the PC counts (I2C, SPI or host bus, or USB behind a port the kernel reports as
  `removable` = `fixed` or `connect_type` = `hardwired`, or a controller in the HAL's short table: the Steam Deck's
  28de:1205, whose port the firmware does not describe). A game controller on USB (ports say `unknown` on most
  PCs) or Bluetooth is left out, so one that is picked up does not turn the screen. An IIO accelerometer, when
  the PC has one, stays the default: IIO sensors are listed first. The HAL logs the first samples of each sensor (`sensors-pc`): lying flat, face up, the
  accelerometer reads z of about +9.8. hid-steam only reports the IMU with its lizard mode off: on
  the Deck it works while the controller is in gamepad mode (hold the Options button). hid-steam's default
  lizard mode stays, because it is what makes the trackpads move the pointer and the controller work as a
  mouse and keyboard on the desktop.
  When the driver or ACPI gives no mount matrix, or a wrong one, `persist.vendor.pc.sensors.accel_mount_matrix`
  sets it in the sysfs file's format (`x1, y1, z1; x2, y2, z2; x3, y3, z3`, finite numbers), e.g.
  `setprop persist.vendor.pc.sensors.accel_mount_matrix "0, 1, 0; 1, 0, 0; 0, 0, 1"` swaps x and y; the HAL
  reads it when it starts. An invalid value is logged and ignored.
  Boards whose firmware gives none have one in the HAL (`kBoardMounts` in `IioSensors.cpp`, by DMI vendor and
  product, from systemd's `60-sensor.hwdb`): the Lenovo Legion Go (`83E1`, portrait panel shown landscape) gets
  `0, 1, 0; -1, 0, 0; 0, 0, 1` (#477), and the Lenovo IdeaPad Miix 510 (`80U1`, `80XE`, BMA222E) gets
  `0, -1, 0; -1, 0, 0; 0, 0, 1` (#566, the screen turned 90 degrees off in every pose without it). The Gateway GWTC116-2
  gets `-1, 0, 0; 0, 1, 0; 0, 0, 1` (left and right were swapped). The property
  still wins over it, and it wins over the driver's.
  The IIO devices are taken in number order (`iio:device2` before `iio:device10`), and on a convertible with an
  accelerometer in the lid and one in the base, the display's (`label` `accel-display`, or `location` `lid`)
  comes first, so it is the one that turns the screen; the base's (`accel-base`, `base`) comes last.
  The accelerometer, gyroscope and magnetometer of a HID sensor hub (Intel ISH, AMD SFH, a Surface's hub) are
  read through their IIO buffers (`/dev/iio:deviceN`, `IioBuffer.cpp`): every sysfs read asks the hub for a
  report of its own, so x, y and z read one after the other came from three reports and moved unevenly (#479);
  a buffer scan holds all three from one report. Until the first scan arrives the sysfs files give the values;
  after it, no new scan means the hub has nothing new. The HAL writes the listeners' rate to each one's
  `in_<type>_sampling_frequency`, and a buffered gyroscope goes up to 100 Hz (the others, and anything read
  through sysfs, stay at 20 Hz). `ueventd.rc` gives the HAL (user `system`) the node, `buffer/enable`,
  `scan_elements/*_en`, `sampling_frequency` and the three `in_<type>_sampling_frequency` files. `setprop persist.vendor.pc.sensors.iio_buffer 0` goes back
  to the sysfs reads. AMD SFH 1.1 (PCI `1022:164a`, the Legion Go) gave the accelerometer ten times too
  small (0.93 m/s² at rest), so Android dropped every sample as free fall; kernel patch `0077` divides the
  firmware value by 10 instead of 100, the 0.01 g its report descriptor declares.
  A sample whose magnitude is outside 9.81 ± 4 m/s² (WindowOrientationListener takes it as accelerating and
  proposes no rotation) is logged with its raw values, scale, offset and whether it came from the buffer or
  sysfs, at most once every 10 s per sensor (`logcat -s sensors-pc`).

</details>

## Storage, memory cards and eMMC

Real SD card readers and USB drives mount normally while internal eMMC, boot partitions and the disk hosting the running OS are protected from `vold`. Dirty drives are checked non-blockingly in the background (falling back to read-only if `fsck` times out).

<details>
<summary>Technical details (<code>patches/system/vold</code> & ISO partition filtering)</summary>

- **Memory cards and internal eMMC**: `rootdir/fstab.pc` lists `/devices/*/mmc_host/*` for card readers, and an
  internal eMMC sits under the same path, so a sysfs pattern cannot tell them apart (#85: vold partitioned the
  disk the PC runs from). Our `system/vold` patch (`patches/system/vold`) ignores a disk when its
  `/sys/.../device/type` is not `SD` (an eMMC is `MMC`), when it is an `mmcblk*boot0`, `boot1` or `rpmb`, or
  when it is the disk behind `/mnt/src`, `/metadata` or `/data` (the running install, also a USB stick).
  On a stick written with the ISO (dd), the third patch leaves out every partition that starts inside the
  ISO 9660 file system (its end comes from the primary volume descriptor): the ISO's EFI and gap partitions
  never become volumes, where a saved file was lost and the boot loader could be overwritten (#435), while
  partitions added after the ISO mount as usual (#510).
  Real SD readers keep working on every PC.
- **Checking memory cards and USB drives** (#471): a dirty exFAT microSD ran `fsck.exfat` at every start until its
  timeout (80 s on 256 GB) inside vold's mount, under the VolumeManager lock, so the user's start and unlock waited
  for it and the screen stayed black on FallbackHome. The second `system/vold` patch checks a public volume
  (vfat, exfat, ntfs, ext4, f2fs) without the lock, one check at a time; the volume shows as checking meanwhile and
  mounts when the check ends. A check that times out is remembered by filesystem type and UUID in
  `/data/misc/vold/public_fsck_timeouts`: the volume mounts read-only (Android shows it as read-only), and later
  starts mount it read-only without a check until it is repaired on a computer (its dirty flag cleared) or a week
  has passed. NTFS's check now has the same timeout as the others.

</details>

## Keyboards, brightness and backlight

- **Laptop function keys:** mapped at boot using systemd's `60-keyboard.hwdb` + `61-pc-keyboard.hwdb` (`pc-keymap`).
- **Screen & keyboard backlight:** enforces a 1% minimum brightness floor so panels don't go black at minimum slider; supports Apple MacBook (`applesmc`) and hardware-controlled EC keyboard backlights (IdeaPad, ThinkPad, Dell, ASUS).
- **Japanese keyboard:** OADG109A layout available in **Settings > System > Keyboard > Physical keyboard > Set up keyboard layouts**.

<details>
<summary>Technical details (AT IDC, <code>pc-keymap</code>, backlight floor & EC sync)</summary>

- **Built-in keyboard**: `keyboard/Vendor_0001_Product_0001.idc` (the i8042 AT keyboard of laptops) sets
  `keyboard.orientationAware = 0`: InputReader turns the arrow keys of a built-in keyboard with the display rotation,
  which sent them the wrong way on a portrait-native panel such as the Chuwi MiniBook X (#142).
- **Laptop keys of the AT keyboard**: the extra keys of a laptop (brightness, microphone mute, display switch) are codes
  each maker picks, and atkbd reports them as "Unknown key pressed" (an HP ZBook Studio G5's Fn brightness keys did
  nothing). `keyboard/pc-keymap` (run by `rootdir/pc-drivers.sh` at post-fs, before the framework opens the keyboard)
  names them as udev does on Linux: it reads systemd's keyboard hwdb (`keyboard/60-keyboard.hwdb`, systemd v262.1,
  unchanged, LGPL-2.1-or-later, see `keyboard/NOTICE.md`; installed as `/vendor/etc/hwdb/60-keyboard.hwdb`), takes the
  records whose `evdev:input:`, `evdev:atkbd:dmi:...` or `evdev:name:...:dmi:...` match lines fit the keyboard and
  `/sys/class/dmi/id/modalias` (udev's lookups and order; a later line wins), and sets each `KEYBOARD_KEY_<code>=<key>`
  with `EVIOCSKEYCODE` (`!<key>` also goes on atkbd's `force_release`). Android's `Generic.kl` already maps the keys it
  gives: `KEY_BRIGHTNESSDOWN`/`UP` (224/225) to the brightness keys and `KEY_MICMUTE` (248) to `MUTE`, the microphone
  mute. `KEY_SWITCHVIDEOMODE` (227) has no Android key and is dropped. Only the AT keyboard (atkbd) is mapped, once at
  boot; USB and other HID keyboards (hwdb `evdev:input:b0003...` records, HID usage codes) could use the same tool
  later. `logcat -s pc-keymap` lists what was set. To update the hwdb, copy a newer systemd release's file unchanged.
  Machines systemd's hwdb does not list yet go in our own `keyboard/61-pc-keyboard.hwdb` (same format, installed as
  `/vendor/etc/hwdb/61-pc-keyboard.hwdb`), which `pc-keymap` reads after systemd's: for each lookup the later file
  wins, as udev's `hwdb.d` order. It holds the Dell Latitude 7410 Chromebook (#448); a record proven there is worth
  sending to systemd.

- **Lowest screen brightness**: with the slider all the way down Android asks for its lowest brightness, which
  is not off, but the panel's raw backlight level came out 0 and many laptop panels (intel_backlight on an HP ZBook)
  turn black there. The saved value kept the screen black after a reboot too. While the display is on, the backlight
  now keeps at least 1% of `max_brightness` or 1 step, whichever is larger (systemd-backlight's floor): in
  drm_hwcomposer (`utils/SysfsBacklightController.cpp`, 1 step on a backlight whose `scale` is `linear`, as amdgpu's,
  where 0 is already the firmware's minimum light) and in the backlight HAL (`lights/Lights.cpp`). Only screen off
  (brightness -1, `bl_power`) turns the backlight off.
- **MacBook keyboard backlight** (#158): applesmc registers the LED `smc::kbd_backlight`, but under the SMC
  platform device, so Android's input reader never attached it to the keyboard and F5/F6 did nothing.
  `touch/idc/apple-kbd-backlight.idc` (installed by `device.mk` for the internal keyboard product ids
  0223 to 0264 of Apple) sets `device.additionalSysfsLedsNode` to that LED, and `rootdir/ueventd.rc`
  makes its `brightness` writable by `system`. The keys then go through Android's own keyboard backlight
  controller (needs the Apple fn keys in media mode, the hid-apple default).
  The IDC file is chosen by vendor and product, so the MacBook's touchpad (`bcm5974`) read it too and became a
  second owner of the LED: the keyboard backlight controller kept one state per device, and the touchpad's
  never saw F5/F6, so it rewrote its own level on every key press and the light only flashed.
  Our `frameworks/native` attaches the extra lights of an IDC file to devices with keys only.
- **Keyboard backlight set by the laptop's own key** (#512): on a Lenovo IdeaPad 5 14ALC05 Fn+Space is handled by the
  EC, which changes `platform::kbd_backlight` (ideapad-laptop, off, low, high) itself. Android's
  `KeyboardBacklightController` owns that LED (it is under the "Ideapad extra buttons" device, and the AT keyboard's
  IDC points at it too) and wrote its own level at the next key press or touchpad touch, so the light went off.
  ideapad-laptop, like asus-wmi, dell-laptop and thinkpad_acpi, reports such a change in the LED's
  `brightness_hw_changed` (`CONFIG_LEDS_BRIGHTNESS_HW_CHANGED`). Our frameworks/native reads it
  (`EventHub::getLightBrightnessHwChanged`, `InputReader::getLightHwChangedBrightness`) and our frameworks/base reads
  it before every write: a new value there is the user's choice, 0 (off) included, kept on user input and restored
  after the 30 s timeout until a backlight key picks a level. A backlight the firmware left lit at boot keeps that
  brightness. A keyboard backlight with fewer than 10 steps and no `keyboard.backlight.brightnessLevels` in its IDC
  gets one level per step (0, 127 and 255 for the IdeaPad's 0 to 2), instead of 10 levels of which several wrote
  the same step. An LED without `brightness_hw_changed` (the Wilco EC's, #448) works as before.

- **Japanese keyboard** (#263): Settings > System > Keyboard > Physical keyboard > Set up keyboard layouts lists **Japanese** (OADG109A),
  `keyboard_layout_japanese` in `frameworks/base/packages/InputDevices`. The symbols follow the key tops (`"` on 2, `@` on the
  key left of `[`, `:` and `*`, `¥` and `|` on the yen key, `\` and `_` on the ro key). The yen, ro, Henkan, Muhenkan and Katakana/Hiragana keys come
  from `Generic.kl`; Hankaku/Zenkaku reaches Android as the grave key, so the layout gives it no character and a `ZENKAKU_HANKAKU` fallback.

</details>

## Touchpads, touchscreens and tablet mode

- **Touchpads:** tap-to-click and tap-dragging are on by default (toggle in **Settings > System > Touchpad**), with calibration profiles for Apple (`bcm5974`/`applespi`), ALPS semi-MT, Elan Chromebooks and Surface/Brydge pads.
- **Tablet mode & touchpad toggle key:** switch manually in **Settings > System** / Quick Settings, or enable **Tablet mode on fold** for 2-in-1s and **Touch-first tablet UI**; laptop touchpad toggle keys (`Fn+F6` etc.) work out of the box.
- **VM pointers:** QEMU `usb-tablet`/`virtio-tablet-pci` act as touch screens; Hyper-V mouse acts as an absolute mouse with visible cursor and scroll wheel.

<details>
<summary>Technical details (touchpad IDC files, semi-MT fixes, Tablet mode & VM pointers)</summary>

- **Touchpad taps**: tap to click and tap dragging (tap, then touch again and move, to drag a window or select
  text) are both on by default. Android left tap dragging off (`touchpad_tap_dragging` read as 0); our
  `frameworks/base` reads it as 1 in `InputSettings.useTouchpadTapDragging`, which turns on libgestures'
  "Tap Drag Enable". Settings > System > Touchpad, "Tap and drag to move items", turns it off.
- **Touchpad calibration**: `touch/idc/` holds IDC files that `device.mk` installs in `/vendor/usr/idc/`.
  `Vendor_04f3_Product_009a.idc` (Elan I2C touchpad of the Acer Chromebook Spin 11 R751T, #86) and
  `Vendor_04f3_Product_0094.idc` (Dell Chromebook 11 3189, #396, same values) lower libgestures' tap pressure
  threshold, because the pad reports pressure 5 to 18 on a light tap.
  `ALPS_semi_MT.idc` (ALPS DualPoint touchpads of the Dell Latitude E6430, #403) is installed as
  `Vendor_0002_Product_0008_Version_0300/0310/0400/0500.idc`, one per semi-MT ALPS protocol version. It turns on
  libgestures' box filter and stationary wiggle filter, so the pointer stops shaking under a resting finger.
  Semi-MT touchpads (`INPUT_PROP_SEMI_MT`: ALPS V3 to V5, older Synaptics and Elantech) know one finger's position;
  the second contact is a corner of the box around the fingers, which stood still and then jumped 4 mm, so a two
  finger scroll became pointer motion, flings and taps (#703, Dell Inspiron N5110). `kernel/patches/0121` keeps
  two fingers on an ALPS V3/V5 pad for up to three packets that come without the finger bitmap, instead of
  ending the second contact, and our `frameworks/native` (`HardwareStateConverter`) moves every contact after the
  first with it, at the offset it had when it landed, as libinput does. `ALPS_semi_MT.idc` turns pinch off, which
  such a pad cannot do. Touchpads without `INPUT_PROP_SEMI_MT` are not affected.
  Apple trackpads (`bcm5974`, #140) reported no position resolution, so libgestures assumed 32 units/mm and
  saw the pad three times too large: two finger scroll and two finger tap never fired.
  `kernel/patches/0018` sets 94 x 92 units/mm (libinput's values for these pads).
  The SPI touchpad of the 12" MacBooks and the MacBook Pro 13,x/14,x (`applespi`, #676) had the same missing
  resolution, and also announced relative axes it never reports, so Android gave it a mouse mapper besides the
  touchpad one and the first click aborted `system_server` (`Expected ACTION_HOVER_MOVE instead of MotionEvent`).
  `kernel/patches/0114` drops the relative axes and sets each pad model's resolution (systemd's hwdb values).
  `Vendor_0a5c_Product_4502.idc` (Surface Pro 7+ Type Cover touchpad over Bluetooth, #354) and
  `Vendor_3175_Product_a001.idc` (Brydge 12.3 Pro+, #166) raise libgestures' Palm Pressure: their contacts
  read above the default of 200, so every touch was taken as a palm.

- **Tablet mode** (#119): on a PC with a touchscreen, a switch in Settings > System and a quick settings tile
  turn it on and off. It is never on by default, and the PC does not go into it by itself: a 2-in-1's tablet mode
  switch (`SW_TABLET_MODE`) turns it on when the screen folds back and off when it unfolds, also when that happened
  while the PC was off, only with Settings > System > **Tablet mode on fold** on (`Settings.Global
  pc_tablet_mode_auto`, off by default, #531). While it is on, the built-in keyboard,
  touchpad and pointing stick are disabled and hidden from apps (games such as Call of Duty Mobile then show
  their touch controls) and the on-screen keyboard shows; USB and Bluetooth keyboards and mice keep working.
  A built-in device that carries the volume, brightness, power or sleep keys (a keyboard, or a touchpad or pointing stick
  sharing its device node with the tablet's buttons) stays on, hidden from apps, and only those keys get through.
  Built-in means what Android calls internal: not on USB or Bluetooth, or an IDC file with `device.internal = 1`
  (the way to mark a laptop keyboard that sits on an internal USB bus). The device that reports the fold or the
  lid is never disabled, and without a touchscreen nothing is.
  Apps also get the touchscreens without keyboard, d-pad and gamepad sources (a HID keyboard collection merged
  into the touchscreen would make games see an external controller).
  The state is `Settings.Global pc_tablet_mode` and
  survives restarts; `PcTabletModeController` in `frameworks/base` does the work and `dumpsys input` lists the
  devices it disabled. Settings > System > **Touch-first tablet UI** (`Settings.Global pc_tablet_mode_switch_ui`,
  off by default; contributed by elminpl, frameworks/base PR #6) also turns the display touch-first while tablet
  mode is on: apps go full screen, the active desk's windows included (#557, #486).
- **Touchpad key** (#260): the laptop's touchpad key (Fn+F6 on an ASUS Vivobook; the kernel's `KEY_TOUCHPAD_TOGGLE`, `KEY_TOUCHPAD_ON` and
  `KEY_TOUCHPAD_OFF`, which `Generic.kl` maps to F21, F22 and F23, or a plain F21 from the keyboard) turns the built-in touchpad off and on.
  Only keys of a built-in device count and they never reach apps. Only the toggle (`KEY_TOUCHPAD_TOGGLE`, F21) is the user's choice and
  survives restarts (`Settings.Global pc_touchpad_off`; `settings put global pc_touchpad_off 0` applies at once). `KEY_TOUCHPAD_ON` and
  `KEY_TOUCHPAD_OFF` (F22, F23) are the embedded controller's state right now: ideapad-laptop sends OFF when a convertible folds and ON when
  it unfolds (#357, Lenovo Flex 5). They apply until the next toggle, setting change, tablet mode change or restart and are never stored.
  Tablet mode keeps the touchpad off by itself and the toggle does nothing then; leaving tablet mode brings back the user's choice. The
  first start after #357 resets a stored "off" once (`pc_touchpad_off_version`), since folding used to store it. The Copilot key
  (Meta+Shift+F23) never touches the touchpad (#345). `PcTouchpadToggleController` in `frameworks/base` does the work; `dumpsys input` shows it.

- **QEMU tablets**: `usb-tablet` and `virtio-tablet-pci` report absolute X/Y positions and mouse
  buttons. The USB one has no `BTN_TOUCH`, so Android dropped it; the virtio one also advertises
  wheel keys, so Android made it a keyboard. In both, clicks did nothing.
  `touch/idc/QEMU_Tablet.idc` sets `touch.deviceType = touchScreen` and the new
  `touch.emulateTouch` property; our `frameworks/native` then classifies the device as a
  single-touch screen and uses the primary button as the touch contact, so a click and drag arrive as
  a touch at the absolute coordinates. The file is installed for QEMU's USB tablet names, the virtio
  tablet's name, and the virtio tablet's vendor/product ID (0627:0003). `device.internal = 1` treats
  it as the VM's built-in panel (the primary display; no external display lookup), and
  `touch.orientationAware = 1` keeps touches aligned when the display rotates. Android draws no
  cursor for a touch screen, so QEMU's own pointer is kept visible with the display option
  `show-cursor=on` (`iso/run_vm.sh` sets it for `--tablet` and `--virtio-tablet`).
- **Hyper-V mouse** (#594): `hid-hyperv` reports absolute X/Y and mouse buttons like QEMU's tablets, but
  `hyperv_drm` hides the host's pointer over the VM window, so as a touch screen it had no pointer at all.
  `touch/idc/HyperV_Mouse.idc` sets `touch.deviceType = pointer` and the new `touch.absoluteMouse`
  property; our `frameworks/native` then classifies it as a single-touch device whose tool is always a
  mouse in range. The touch mapper's pointer mode sends mouse events with the cursor position, each
  axis spanning the whole display (not the fixed scale of drawing tablets), so the pointer follows the
  host's pointer, hovering works, and the left, right and middle buttons are mouse buttons. The wheel
  scrolls like a mouse wheel: for an absolute mouse the touch mapper reads `REL_WHEEL`/`REL_HWHEEL`
  (high resolution when the kernel offers it) and sends mouse scroll events at the pointer.

</details>

## Game controllers

- **Xbox Wireless Adapters (`xone`):** retail USB dongles (`045e:02e6`, `045e:02fe`) and built-in ASUS/Lenovo/Surface Book 2 adapters; press the adapter button then the controller pair button (Microsoft firmware downloads automatically on-device with SHA-256 verification).
- **Xbox 360 Wireless Receiver (`045e:0719`):** up to 4 controllers via built-in `xpad` (no firmware needed).
- **Lenovo Legion Go 2:** XInput mapping fix + Precision Touchpad support.

<details>
<summary>Technical details (<code>xone</code>, <code>pc-xone-firmware.sh</code> & Legion Go 2)</summary>

- **Lenovo Legion Go 2 controller** (#236, 17ef:61eb in XInput mode): `xpad` reports it as "Generic X-Box pad",
  with the right stick on `ABS_RX`/`ABS_RY` and the triggers on `ABS_Z`/`ABS_RZ`. Android's `Generic.kl` reads
  `ABS_Z`/`ABS_RZ` as the right stick, so the triggers moved the right stick.
  `gamepad/Vendor_17ef_Product_61eb_Version_0100.kl` (installed in `/vendor/usr/keylayout/`) maps it like the
  Xbox 360 pad; version 0100 limits it to the `xpad` node, so the controller's HID keyboard, mouse and
  touchpad (version 0110) keep `Generic.kl`. The touchpad is a Windows Precision Touchpad, but `hid-lenovo-go`
  claimed every interface and generic hid-input folded its contacts into one `BTN_TOUCH`/`ABS_X`/`ABS_Y` set,
  so it never moved the cursor. `kernel/patches/0030` rejects that interface in `hid-lenovo-go` so
  `hid-multitouch` drives it.
- **Xbox Wireless Adapters** (#704): the Xbox Wireless Adapter for Windows, first model (045e:02e6) and the smaller
  second one (045e:02fe), and the built-in adapters of some ASUS and Lenovo PCs (045e:02f9) and of the Surface Book 2
  (045e:091e), with the Xbox One and Series controllers paired to them. The driver is
  [xone](https://github.com/dlundqvist/xone) (GPL-2.0, our fork [mateusseiboth/xone](https://github.com/mateusseiboth/xone),
  branch `lineage-pc`), built out of tree by `kernel/build_xone.sh` (the commit is pinned in the script; it builds
  unchanged against 7.2). Only its wireless side is built (`XONE_WIRED=0`): a controller on a cable stays with the
  built-in `xpad`, as before. ueventd loads `xone_dongle` from the adapter's USB id and the controller drivers
  (`xone_gip_gamepad`, headset, chatpad, guitars and drums) from their `gip:` aliases. mt76x2u listed the two retail
  adapters as Wi-Fi cards (they are MT7612U chips) and took them first; `kernel/patches/0122` leaves them to xone.
  Pairing: press the button on the adapter, then the pair button on the controller.
  The adapter runs Microsoft's firmware, which is not ours to ship. `rootdir/pc-xone-firmware.sh` takes it from the
  adapter's Windows driver on Windows Update, as xone's own `install/firmware.sh` does: when an adapter is plugged in
  (`pc-usb-modeswitch` sets `vendor.pc.xone.plugged`, init starts `pc-xone-firmware`) and its file is not stored yet,
  it downloads the cabinet (about 200 KB, on any working network), checks its pinned SHA-256, unpacks the firmware
  with `pc-cabextract` (built on [libmspack](https://github.com/kyz/libmspack), LGPL-2.1, our fork
  [mateusseiboth/libmspack](https://github.com/mateusseiboth/libmspack) at `external/libmspack`; Microsoft packs these
  with LZX, which toybox cannot read), checks the file's own SHA-256 and keeps it in `/metadata/pc-firmware/xone`
  (kept by updates). The kernel only looks in `/vendor/firmware`, so each `xone_dongle_<id>.bin` has an empty
  placeholder there and the stored file is bound over it (at post-fs on later boots), then the adapter is bound to
  `xone-dongle` again so it asks for the file once more. A failed download retries for about 40 minutes and again
  on the next plug or boot; `setprop persist.vendor.pc.xonefw.download 0` turns the download off. Check:
  `logcat -s pc-xone-firmware`, `getprop vendor.pc.xone.state` (`downloading`, `installed` or `failed`) and
  `dmesg | grep xone`.
- **Xbox 360 Wireless Receiver** (045e:0719): the built-in `xpad` drives it (`CONFIG_JOYSTICK_XPAD=y`), up to four
  wireless Xbox 360 controllers, each its own gamepad with Android's `Generic.kl`. No firmware is needed.

</details>

## Slow drivers, module loading and wake-ups

- **Boot stability:** slow-probing modules load asynchronously in the background and `ueventd` loads modules on `add` events only.
- **Sleep & wake-ups:** disables spurious wakes from touchpads, sensors, USB mice and wired NICs; defaults to `deep` (S3) when available (override with `persist.vendor.pc.mem_sleep=s2idle` or `androidboot.pc.mem_sleep=s2idle`), enters deep doze on manual sleep, and supports closed-lid docked mode with an external monitor.

<details>
<summary>Technical details (<code>pc-slow-modules.sh</code>, <code>pc-wakeup.sh</code>, S3/doze & resume quirks)</summary>

- **Slow drivers**: `kernel/modules.blocklist` keeps modules whose probe takes seconds out of ueventd, which loads
  one module at a time and makes no device node meanwhile; `rootdir/pc-slow-modules.sh` loads them in the
  background. hp-wmi took 2 s on an HP Pavilion x360, long enough for apexd to give up and Android to reboot in a
  loop (#80). The same script gives the PC's DMI alias (`/sys/class/dmi/id/modalias`) to modprobe once more after the
  coldboot, blocklist included: a module that matches the PC by its DMI table and probes from its `module_init` cannot
  wait for a missing part and fails the load when ueventd brings it in before the drivers it uses. On the Xiaomi Mi Pad 2,
  x86-android-tablets asked for the LPSS PWM before pwm-lpss-platform had bound it (`probe deferral not supported`), and
  the BQ27520 fuel gauge it creates never came, so there was no battery level (#579). Each module still decides by its
  own table, and the loaded ones only answer that they are.
- **Drivers load on "add" only**: ueventd loaded a device's modules on every uevent with a `MODALIAS`, also
  `bind`, `unbind`, `change` and `remove`. A module whose init binds a device and then fails looped forever, since
  each try sends a new bind and unbind: dell-wmi-sysman on a Dell Latitude E5570 (BIOS interfaces present, no
  attribute instances, `-ENODEV`) was tried about 37 times a second, 186 s of ueventd time in the first 217 s of a
  boot, and its three lines per try filled three quarters of the kernel log (#606). `patches/system/core` makes
  ueventd load modules for `add` uevents only, as udev does (`80-drivers.rules`); coldboot regenerates `add`.

- **Wake-ups**: `rootdir/pc-wakeup.sh` stops touchpads, touch screens, IIO sensors and the sensor hub behind them
  (light and proximity sensors woke a PC from S3 by themselves), USB devices that are not keyboards and wired network
  cards from waking a sleeping PC; a closed laptop wakes only from the power button or lid.
  A firmware that lists S3 but sets the "low power S0" flag made the kernel sleep with `s2idle`, which drained a Lenovo
  ThinkBook 21DM (i5-1235U) by 4% an hour with the lid closed: `pc-wakeup.sh` selects `deep` (S3) in
  `/sys/power/mem_sleep` when the firmware offers it. `androidboot.pc.mem_sleep=s2idle` on the kernel command line keeps
  `s2idle` for a machine whose S3 does not resume ([#121](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/121)).
  The Apple NVMe controller `106b:2003` (MacBook10,1) hung every suspend, S3 or `s2idle`, when it went into D3cold:
  `kernel/patches/0115` adds the nvme quirk `no_d3cold` and sets it for that controller
  ([#677](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/677)). Another controller can be given it
  with `nvme.quirks=VID:DID:no_d3cold` on the kernel command line.
  `setprop persist.vendor.pc.mem_sleep s2idle` writes `s2idle` to `/sys/power/mem_sleep` at once and at every boot,
  also on a machine whose kernel picks `deep` by itself (#301); any mode the kernel lists works, and the property
  wins over `androidboot.pc.mem_sleep=`. While the PC sleeps with S3, runtime PM leaves PCI bridges, LPSS, SMBus and the PMC awake
  (`DeviceTuning`). A USB host controller and its root hubs keep `power/wakeup` `enabled` only while a device behind them may wake the PC (a USB keyboard); the others get `disabled`, checked again at every device change and when the screen turns off (`power/UsbWakeup.cpp`). An armed controller aborted every sleep for a port event of a USB mouse that may not wake the PC (`xhci_hcd 0000:00:14.0: PM: failed to suspend: error -16` on a Dell Latitude E6430), so the PC never slept and its fan kept running ([#696](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/696)). A closed lid keeps a docked laptop awake. With the lid closed and a monitor connected the monitor becomes the default display and the built-in panel turns off (new apps open on the monitor); `rootdir/device_state_configuration.xml` (installed in `/vendor/etc/devicestate/`) declares the DOCKED, LID_CLOSED and LID_OPEN device states for it, with `change_default_display_lid_closed` turned on in `vendor/pc/ui` (#279). A PC whose lid switch never reports stays in LID_OPEN. A wake alarm
  (the lock screen's lock after timeout, a sync) wakes the PC without turning the screen on: the power button's
  `KEY_WAKEUP` after a resume goes out only when something else than the clock woke it (`kernel/patches/0016-*`). The firmware's ACPI companion of a device (`device:44` in `dmesg | grep "woken by"`) counts only when that device may wake the PC (`0038-*`, #286); the log names the device behind it. The charger's and the battery's wakeup events never count (an HP ZBook Studio G5 notifies the charger on every resume), and a suspend aborted before the PC slept (`PM: Wakeup pending, aborting suspend`) sends no `KEY_WAKEUP` unless the power button was pressed (`0067-*`). A Realtek PCIe card reader no longer aborts a suspend with `PM: active wakeup source: mmc0` when it is woken during the suspend itself (`0068-*`, from linux-next, #426). A Switch Pro Controller or Joy-Con paired over Bluetooth no longer holds the suspend for about 13 s per LED (`nintendo ...: timeout waiting for input report`, then `Setting an LED's brightness failed (-110)`), a window in which any wake event aborted it: its reports come through uhid from the Bluetooth stack, which is frozen by then, so `0080-*` sets the controller apart from before the tasks freeze until they run again and its LEDs stay as they are (#479).
  When the lid, the power button or a sleep key sleeps the PC, it goes into deep doze at once, also on the charger
  (`config_pcDeepIdleOnUserSleep` in `vendor/pc/ui`, read by `DeviceIdleController` in our `frameworks/base`), so
  apps' wake alarms wait for the doze maintenance windows (the first after 1 hour, then 2, 4 and at most 6 hours
  apart) instead of resuming the PC from S3 a few seconds after it slept (#323). Only alarm clocks still wake it:
  the alarms allowed while idle, which Android gives to every alarm of the system's own services and of the
  allowlisted apps (DHCP timers, Wi-Fi config writes, Play services' heartbeat, the hourly Settings battery job),
  wait for the next window too, since they resumed the PC every few minutes (`AlarmManagerService`, #593). A sleep
  after the screen timeout keeps the normal doze, and
  turning the screen on leaves deep doze as usual (after unlocking when the lock screen shows).
  Android suspends only once every display is off. A private virtual display an app keeps in the background (the Tencent
  app store's 1x1 `install_display_yyb`) is never blank and never got a state, so it counted as on and the PC stayed
  awake with the lid closed, notification sounds included, until the app let it go: our `frameworks/base`
  `DisplayManagerService` leaves never-blank displays out of that count (#351).
  The Wacom touch screen of the Lenovo IdeaPad Flex 5 14ARE05 (056A:5218) is reset on resume, since it answered
  all ones after S3 and touch stayed dead until the next resume (`kernel/patches/0017-*`, #136).
  An I2C touchpad or touch screen that does not answer the power-on command on resume (its power was cut for
  the sleep and it is still starting, like the SYNA3602 0911:5288 touchpad of the Infinix INBOOK X3 Slim after
  S3) is reset the way it is at boot, retrying a second apart, instead of staying dead until the next boot
  (`i2c-SYNA3602:00` as `last_failed_dev` in `/sys/power/suspend_stats`; `kernel/patches/0092-*`, #524).
  ASUS laptops run the firmware's hotkey INIT again on every resume (`asus-wmi`, `kernel/patches/0095-*`): the
  Vivobook K6502HC keeps the "hotkey driver present" flag that INIT sets in EC RAM, the EC clears it in S3, and its Fn
  keys (volume, brightness, keyboard backlight) stopped after the first sleep until a reboot (#552).
  A touch screen contact that never gets its release (the same screen, #136) no longer kills touch until the
  screen is locked: InputDispatcher (our `frameworks/native`) ends the old touch when the next finger goes down,
  also when it goes down as a second pointer while only gesture monitors (swipe-up) hold the old contact.

</details>

## Device-specific hardware notes

Model-specific drivers, on-device firmware fetchers and display/sensor quirks included in the image:

- **Huawei MateBook 2016 HZ-W19** (volume rocker, GC5024 camera)
- **Samsung Galaxy Book 12 (`SM-W720`)** (ALC298 smart amps, DisplayPort AUX OLED brightness, QCA6174 BT)
- **Mobile Demand Flex10A** (Silead GSL3680 touchscreen firmware & portrait-mounted display orientation)
- **Gateway GWTC116-2** (Silead touchscreen firmware)
- **Dell Latitude 7410 Chromebook Enterprise (`drallion`)** (ISH sensor hub firmware, ChromeOS EC sensors, Wilco EC keyboard backlight & brightness keys)

<details>
<summary>Full device-specific hardware & firmware notes</summary>

- **Huawei MateBook 2016 HZ-W19**: tested on 20261204-2053. Sound, Wi-Fi on 5 GHz, Bluetooth, sensors, suspend and battery work. The volume rocker works without any option on 20261214-1847 (the `intel_hid` fix was accepted upstream). The GalaxyCore GC5024 camera works, with normal colours, on 20261221-1630 (#483); the FPC fingerprint reader has no driver.

- **Samsung Galaxy Book 12 (SM-W720)** ([#154](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/154), 🔧 not
  confirmed on the PC yet):
  - Speakers: the ALC298 has two smart amplifiers on the codec's I2C bus that none of the other Samsung fixups
    wake. `kernel/patches/0026` adds a fixup for subsystem 144d:c14f (`model=alc298-samsung-sm-w720` forces it) that
    sends the sequence of the Windows driver (the two amplifiers, the codec's own registers, speaker or headphone
    routing by jack) at every codec init, so a resume sends it again. The volume controls are the generic ones.
  - Brightness: the OLED panel ignores the backlight class and takes its brightness through DisplayPort AUX
    writes. `pc-oled.sh` (`lights/`, started by `init.pc.rc`, this model only: DMI product `Galaxy Book 12`) runs
    `pc-oled-brightness watch` (`external/SamsungGalaxyBook12`, our fork, with `patches/external/SamsungGalaxyBook12`
    adding its Android.bp), which sends every value Android's slider writes to the backlight file to the panel and
    sends it again after a suspend. Below about 40 of 100 the panel flickers (Teetoow's note). It needs the fork in
    the tree; without it `device.mk` skips the tool.
  - Bluetooth: see [QCA6174 Bluetooth address](Hardware-Connectivity-and-Cameras#bluetooth) (the QCA6174 had no address of its own).

**Touchscreen firmware of the Mobile Demand Flex10A (#294).** Its Silead GSL3680 (ACPI `MSSL1680:00`) needs a firmware
that is not in linux-firmware, and kernel patch `0049` gives it the name `silead/gsl3680-mobiledemand-flex10a.fw`
(10 fingers, 1984x1280, DMI `MobileDemand` / `Flex10A` / board `02.PMA.EMH88111V03`). The firmware comes from the
maker's Windows driver package that the reporter published on the issue, so it is not shipped either:
`rootdir/pc-touch-firmware.sh`, on that DMI only, downloads the package (sha256
`8db5939f663a16d1b7734f82f2ef7c298faed88b86b2ebcf43bfaead9ea8fc9f`, unmetered network, 7 tries as above), takes
`SileadTouch.fw` out of it (sha256 `cb0512080633805056f0aeef398935f2ba8b5ada5f28eb499ff9d8865d1adef3`) and converts
it: every byte XOR `0x88` is C source, and the 5280 `{address,value}` pairs of `GSL_TS_CFG` are written as packed
little-endian 32-bit pairs (42240 bytes, sha256 `61562824a9533343000d7ff5b389bec9494bc64db3328e04382888267b9419af`),
the raw format mainline `silead.c` loads (as in onitake/gsl-firmware). It uses `unzip`, `od`, `awk` and `xxd`. The
result is kept in `/metadata/pc-firmware/silead`, bound over the empty placeholder `silead/gsl3680-mobiledemand-flex10a.fw`
(at post-fs on later boots), and `silead_ts` is bound to the device again once per boot (marker in `/dev`).
`persist.vendor.pc.touchfw.download=0` turns the download off; log: `logcat -s pc-touch-firmware`.

**Touchscreen firmware of the Gateway GWTC116-2.** Same script, same folder: its Silead chip (ACPI `MSSL1680:00`) asks
for `silead/mssl1680-gateway-gwtc116-2.fw`, the name kernel patch `0107` gives it with the panel's range and the
mirrored x (DMI `GPU Company` / `GWTC116-2`). The file was cut out of the laptop's Windows driver `SileadTouch.sys` and
is in [andymenard/gwtc116-linux](https://github.com/andymenard/gwtc116-linux) in the format `silead_ts` loads (38280
bytes, sha256 `fb36a08e3c52db26eb7fa952bf52400dacb599973e7394f3ac8baaffac40213e`); the script downloads it from a fixed
commit, from jsDelivr's mirror of it when `raw.githubusercontent.com` fails, as `pc-bt-firmware.sh` does. The range comes from that repository's 9-point calibration.

**Dell Latitude 7410 Chromebook Enterprise (drallion, #448).** Its sensors and keyboard backlight come through three
parts, two of them in the kernel (`kernel/pc.config`, patch `0079`):
- *ISH firmware.* The Intel Integrated Sensor Hub runs ChromeOS's own firmware. The kernel (`ishtp-fw-loader`) loads the
  file named by the `firmware-name` property of the ISH in the ACPI tables, here `intel/drallion_ish.bin` (the log says
  `Direct firmware load for intel/drallion_ish.bin failed with error -2`); it is not in linux-firmware, whose
  `intel/ish/` holds other, newer platforms and ships as before. `rootdir/pc-ish-firmware.sh` has a table (file, URL,
  sha256 of the package and of the file) and, once the system is up and the network is not metered, downloads the file of
  the board (`/sys/class/dmi/id/board_name`, `Drallion`) when the PC has an ISH (the package the reporter published on
  #448, checked against both sums), keeps it in `/metadata/pc-firmware/ish`, and binds it over the empty placeholder
  `/vendor/firmware/intel/drallion_ish.bin` (`ish/firmware/placeholder/`, `device.mk`; at post-fs on later boots, for
  the board alone, so an ISH still probing then finds the file when its loader asks; each bind is logged). Whether the
  file is already bound is looked up by its real path in `/proc/mounts` (`/vendor` is a link to `/system/vendor`): by
  the `/vendor` path it never looked bound, and every run bound it again over the last one. The
  kernel's "Direct firmware load" line was the test at first: by the time the system was up the audit messages had pushed
  it out of the 256 KiB kernel log, and nothing was downloaded. If the ISH runs no firmware once the file is in place
  (only the loader's ishtp client, `{C804D06A-...}`, is on the bus), it is bound to `intel_ish_ipc` again once per boot
  (marker in `/dev`), which is what the reporter did by hand. Another board needs one line in the table and one
  placeholder. `persist.vendor.pc.ishfw.download=0` turns the download
  off; log: `logcat -s pc-ish-firmware`. The table is read through a pipe, never a here-document: `sh` (mksh) writes a
  here-document to a file in `/data/local`, which an encrypted `/data` cannot take at post-fs (its key comes at
  post-fs-data), so the post-fs run exited with status 1 before it bound anything. The ISH then waited for the
  download run at boot_completed, after the sensors HAL had already reported no sensors. `pc-bt-firmware.sh` and
  `pc-b43-firmware.sh` read their tables the same way.
- *Sensors.* `cros_ec_ishtp` and the ChromeOS EC's IIO drivers (`cros-ec-accel` with the labels `accel-display` and
  `accel-base`, `cros-ec-gyro`, `cros-ec-mag`, `cros-ec-lid-angle`) make the devices, and the sensors HAL
  (`sensors/IioSensors.cpp`) takes them by their channels as any IIO device (`in_accel_x_raw`, in m/s², rad/s and
  gauss). The EC's devices give one `scale` (and no `offset`) for the whole device, not `in_accel_x_scale` or
  `in_accel_scale`, so a channel's scale and offset are read from the channel, then its type, then the device; with
  only the channel's and the type's files the accelerometer gave raw counts (|a| about 8350 m/s² at rest) and the
  screen never turned. Three things are particular to the EC: its accelerometer reports the force
  that holds the device up, as Android does, where a HID one reports the opposite, so the HAL keeps its sign
  (`DriverTraits`, by the device name `cros-ec-`); a sensor of the EC produces nothing until `sampling_frequency` is set
  and 0 turns it off, so the HAL writes the listeners' rate on activation and 0 when the last one goes (accelerometer,
  gyroscope and magnetometer); and the hub is announced by the ISH client of the EC (`/sys/bus/ishtp/devices/{7B7154D0-...}`)
  or by `cros-ec-accel`, `cros-ec-gyro` and `cros-ec-mag` platform devices, so the HAL waits for the IIO devices as it
  does for HID hubs (SensorService reads the list once, at boot). At post-fs the ISH is only starting to boot its
  firmware, so neither is there yet when the HAL starts: with a non-empty `/vendor/firmware/intel/*_ish.bin` in place the
  HAL waits up to 20 s for the EC's client before it counts the IIO devices. What that wait found goes to
  `vendor.pc.sensors.iio_wait` (`ISH starting: 5 IIO devices, settled after 3400 ms`, in the logs' `getprop.txt`).
  Restarting the HAL later does not help, since SensorService keeps the list it read at boot: on the boot that
  downloads the file the sensors come after that list, and they are in Android from the next start. The display's accelerometer is listed first and turns
  the screen; the EC's standard frame of the lid sensor is Android's, so no mount matrix is needed. The base's
  accelerometer, gyroscope and magnetometer sit in the keyboard, so their axes are the base's, not the screen's.
- *Keyboard backlight.* It is not on the ISH's EC but on the Wilco EC of the main board (ACPI `GOOG000C`): `CONFIG_WILCO_EC`
  registers the LED `platform::kbd_backlight`. `wilco_ec` links against `cros_ec_lpcs`, which refused to load under
  MrChromebox's firmware (`cros_ec_lpcs: unsupported system.`: BIOS version without `Google_` and vendor `Google`, not
  `GOOGLE`), so patch `0079` lets it load, registering nothing, when the Wilco ACPI device is there.
  `keyboard/Vendor_0001_Product_0001_Version_ab83.idc` (the untranslated i8042 keyboard; it repeats the orientation line of
  `Vendor_0001_Product_0001.idc`, which a version-specific file replaces) points the keyboard at that LED, and
  `rootdir/ueventd.rc` makes its `brightness` writable by `system`, so the backlight keys go through Android's own
  controller. That controller (`KeyboardBacklightController`, frameworks/base) owns the LED from then on: it writes its
  level at every user input and 0 after `config_keyboardBacklightTimeoutMs` (30 s) and with the screen off; the EC
  never changes the level by itself. A new backlight started in ambient mode, where the level is the ambient light's
  value, and with no light sensor that value stayed 0: a key press turned the backlight off, whatever was written to
  the LED. Our frameworks/base follows the ambient value only once a light sensor gave one, and a new backlight starts
  at `config_keyboardBacklightDefaultBrightness` (127, the middle level): it lights with the first key press, goes off
  after 30 s without input, and the backlight keys change it.
- *Display brightness keys.* The Wilco EC's keyboard sends them as `E0 15` and `E0 11`, which atkbd reports only as
  `MSC_SCAN` `0x95` and `0x91` (getevent), with no key. systemd's keyboard hwdb has no Drallion record, so
  `keyboard/61-pc-keyboard.hwdb` names them by DMI (`svnGOOGLE:pnDrallion*`, `GOOGLE Drallion360/Drallion` under
  MrChromebox's firmware, and `svnGoogle` too): `KEYBOARD_KEY_95=brightnessdown`, `KEYBOARD_KEY_91=brightnessup`.
  `pc-keymap` sets them with `EVIOCSKEYCODE` at boot, and `Generic.kl` turns them into Android's brightness keys.

**Screen and touch orientation of the Flex10A (#294).** The panel is 800x1280 portrait (DSI), mounted in the landscape
case with its top on the left, so the firmware's screens are sideways. Kernel patch `0054` adds it to
`drm_panel_orientation_quirks` (same DMI, exact match) as right side up, the Steam Deck's entry: the connector's
`panel orientation` property reaches SurfaceFlinger through drm_hwcomposer's `getDisplayPhysicalOrientation`
(`ROT_90`), Android takes the display as landscape (1280x800, install orientation 90) with no manual rotation, and
the console turns too. Touch follows it the way it does on the Deck: the input viewport carries the install
orientation (frameworks/base, #283) and `TouchInputMapper` undoes it for a built-in touch screen
(frameworks/native, #283), before the display rotation, so the touch screen must report in the panel's own frame.
The Silead controller's x runs along the panel's long side (the 1984 of the size; with the screen turned by hand,
a swipe from the left edge to the right moved like a swipe up from the bottom), so `0049` sets
`touchscreen-swapped-x-y`. No IDC file is needed: `silead_ts` is on I2C, so it is a built-in touch screen,
orientation-aware by default and tied to the built-in display. The direction of the panel's short axis was not
reported; if a touch at the top left lands at the bottom left (or top right), `touchscreen-inverted-y` (or
`-inverted-x`, on the controller's axes, before the swap) goes into `0049`. A rotation chosen by hand before this
stays saved and now applies on top of the landscape one: set the screen back to its normal rotation once.

</details>
