Microsoft Surface kernel patches (`linux-surface`), `iptsd` touchscreen and pen support, Type Cover quirks, and Surface-specific drivers.

**Contents**

- [Surface devices](#surface-devices)
- [Touch screen and pen (iptsd)](#touch-screen-and-pen-iptsd)

---

## Surface devices

Builds include `linux-surface` 7.2 kernel patches (acting only on Surface hardware) plus dedicated support for:

- **Buttons & Type Cover:** Intel HID 5-button volume/power hold fix, Surface Pro 3 wake button, Type Cover keyboard classification, and built-in Intel VMD/RST NVMe support.
- **Networking & Sensors:** Marvell Wi-Fi (`wlan0` + Surface Pro 3 suspend fix) and Surface Go 2/4 sensors.
- **Model-specific support:** Surface Pro 7 SOF DMIC microphones, Surface Laptop 7th Ed (Intel `MSHW0551`) SAM battery/charger and OV02C10/VD55G0 cameras.

<details>
<summary>Technical details (<code>linux-surface</code> patch sets & model fixes)</summary>

Microsoft Surface PCs need drivers and quirks that upstream Linux does not have yet. `kernel/build_kernel.sh`
applies them from [linux-surface](https://github.com/linux-surface/linux-surface), through our fork
[mateusseiboth/linux-surface](https://github.com/mateusseiboth/linux-surface) (`external/linux-surface`),
using its patch sets for the kernel's version (`patches/7.2`): the IPTS and ITHC touch screens and pens
(the raw data goes to iptsd), Marvell Wi-Fi and Bluetooth quirks, the Surface Aggregator's RTC and
devices, buttons, Type Cover, shutdown and GPE quirks, Surface 3 and Surface Laptop 4 AMD fixes, and
ath10k's board file options. They only act on Surface hardware, and `kernel/pc.config` builds the drivers
they add as modules. Two sets are left out: `secureboot` (its NX revert changes nothing with
`CONFIG_EFI_DXE_MEM_ATTRIBUTES`, and Android does not hibernate) and `cameras` (it changes ACPI device
enumeration on every PC). Four of its patches are taken one by one for the IPU3 cameras of the Surface Go: the
TPS68470 I2C daisy chain, the DW9719 probe delay and two OV8865 fixes (#426).

The volume buttons of the Intel HID 5-button array (Surface Go and Pro, other tablets) repeat while held:
`kernel/patches/0009` reports the release the firmware sends instead of a whole key stroke on the press,
once the array has sent a release, and lets the keys go before a suspend (#63).

The power button of that array is reported the same way (`kernel/patches/0059`): the key stays down until the
release the firmware sends (0xcf), so a long press opens what Settings sets for it (the power menu, the
assistant) instead of sleeping the PC like a short one. Before, KEY_POWER went down and up within microseconds
however long the button was held. The first press after a start is still a whole stroke, as for the volume buttons.

Surface keyboard covers (Type Cover) are classified as alphabetic keyboards in our frameworks/native fork
(inputflinger); the kernel's Intel VMD is built in (`CONFIG_VMD`), so the initrd finds an NVMe
disk behind Intel RST on Surface, Dell and HP laptops. The Go 2 and Go 4 accelerometer and light sensor
should work through the sensors HAL below (not yet confirmed on those devices).

Marvell Wi-Fi (`mwifiex`: every Surface Pro 3 to 7, Surface Book, Surface Laptop 1 and 2) names its
interface `wlan0` here, not `mlan0` (`kernel/patches/`): Android's Wi-Fi only uses `wlan0`.
When its firmware does not activate host sleep during a suspend (the Surface Pro 3 does not while the
station is disconnected, which is always the case at that point: Android sets no WoWLAN trigger, so cfg80211
disconnects first), the driver cancels the host sleep configuration and, as no WoWLAN trigger is set, suspends
without it (`kernel/patches-on-surface/0008`, #539). Before, the suspend was aborted with -14 again and again, and the
configuration left in the firmware dropped broadcast frames (DHCP) after the wake until Wi-Fi was turned off and on.

The Surface Pro 3's buttons (`MSHW0028`, `surface_pro3_button`) report nothing while the system sleeps: a power press
woke it, or aborted a suspend still in progress (`Abort: Last active Wakeup Source: MSHW0028:00`), but Android saw no
key and slept again 200 ms later, so the screen took several presses to come on (#570). The driver now reports such
a press on resume as `KEY_WAKEUP` (`kernel/patches-on-surface/0009`); volume and Home presses still only wake it.

The Surface Laptop for Business 7th Edition with Intel (`MSHW0551`, #576) showed no battery: its ACPI tables have no
control method battery or AC adapter, the battery is behind the Surface Aggregator Module, and linux-surface's ACPI entry
for `MSHW0551` reused the device group of the Snapdragon Surface Laptop 7, which takes its battery from the Qualcomm
battery manager. `kernel/patches-on-surface/0010` gives the ACPI entry its own group with the SAM battery and AC adapter
(`surface_battery`, `surface_charger`); the devicetree models keep theirs.

The same laptop's front camera, an OmniVision OV02C10 (`OVTI02C1`) behind the IPU7, runs from a fixed 12 MHz clock, and
`ov02c10` only knew 19.2 MHz (`external clock 12000000 is not supported`, #629). `kernel/patches/0025` (floopflop's
SL_Intel_Linux change, credited in the patch) sets both PLL multipliers to 640 instead of 400 at 12 MHz, which gives the
same link frequency and frame rate. Its IR camera (`SMO55F0`, ST VD55G0) is the one of the Surface Pro 9 (`build_vd55g0.sh`).

The Surface Pro 7's built-in microphones are DMICs behind the DSP, and its NHLT table is empty, so the kernel
would leave the audio controller to legacy HDA (no microphone). A kernel patch (`kernel/patches/`) picks SOF
for it by DMI and sets two DMICs. `rootdir/pc-audio.sh` then finds the card's `DMIC` capture PCM and sets
`vendor.audio.mic.alsa` (`CARD_0_DEV_6`); the audio HAL in our `hardware/interfaces` fork opens that PCM
for the built-in microphone (any SOF card gets it), instead of the headset's on device 0. `pc-mixer` turns on
the DSP microphones' `Dmic0 Capture Switch`, which starts off on SOF cards (the level stays as the topology sets it).

</details>

## Touch screen and pen (iptsd)

Multitouch and stylus input on **Surface Pro 4–9+**, **Surface Book 1–3** and later IPTS/ITHC models is handled automatically by `iptsd` (including suspend/resume recovery). Custom tuning files can be dropped into `/data/vendor/iptsd/`.

- **Surface Go 2 / Go 3 Type Cover:** `pc-typecover.sh` automatically recovers touchpads stuck in mouse mode and fixes USB suspend errors.

<details>
<summary>Technical details (<code>pc-iptsd.sh</code>, presets, suspend patches & <code>pc-typecover.sh</code>)</summary>

On the Surface Pro 4 to 7 and Surface Book 1 to 3 (IPTS) and later models with ITHC, the kernel only
delivers raw touch data (heatmaps and stylus reports) on a hidraw node. linux-surface's
[iptsd](https://github.com/linux-surface/iptsd), built from our fork
[mateusseiboth/iptsd](https://github.com/mateusseiboth/iptsd) (`external/iptsd`, branch `lineage-pc`),
turns it into multitouch and stylus events through uinput: InputReader sees `IPTSD Virtual Touchscreen`
and `IPTSD Virtual Stylus` as touch screens of the built-in display (`INPUT_PROP_DIRECT`, a virtual bus),
so no `.idc` file is needed.

At boot `touch/pc-iptsd.sh` checks whether the PC is a Surface (DMI vendor), then runs
`iptsd-check-device` on every hidraw node and sets `vendor.iptsd.touchscreen` (or
`vendor.iptsd.touchpad`) to the node it finds. It keeps running (every 3 seconds): after a suspend the MEI
bus resets and IPTS comes back under a new hidraw name, so a node that is gone is dropped and the new one
is handed over (iptsd follows IPTS after a resume). The nodes are only checked again when the list of HID
devices under `/sys/bus/hid/devices` has changed, and for ten rounds after that (and once every ten rounds
as long as no node is found). A node it has not seen before keeps the PC awake for 15
seconds (a wake lock with a timeout, once per node): iptsd switches IPTS to its multitouch mode as it starts,
and a suspend attempt in the middle left the touch screen dead until the next resume (#61). `touch/pc-iptsd.rc` (re)starts `iptsd-touchscreen` (or `iptsd-touchpad`) on every change, as the `system` user (the hidraw nodes and `/dev/uinput` are `system`'s), in
the `iptsd` SELinux domain. Other PCs skip it at once. The ithc driver (Surface Pro 8/9 and later) also makes three input devices of its
own (`Intel Touch Host Controller`, `... Touchscreen`, `... Stylus`) that duplicate iptsd's: their wakeup sources
abort every suspend attempt, so `rootdir/excluded-input-devices.xml` keeps InputReader from opening them at all
(ithc brings them back as new devices after each resume, so inhibiting them never held) (#129). The ipts driver (Surface Pro 4 to 7, Surface
Book 1 to 3) has the same duplicates, named `IPTS VID:PID` with `Touchscreen` and `Stylus` suffixes: the list holds every
VID:PID iptsd has a preset for plus the Surface Pro 7's `045E:099F` (#190). The MEI controller also removes its clients
(ipts among them) in its own suspend callback, and the HID device's removal uevents made a listener's wakeup source
active, so every s2idle attempt of a Surface Pro 7 aborted 13 ms after `Stopping IPTS`. A kernel patch
(`kernel/patches-on-surface/0001-*`, applied by `build_kernel.sh` after the linux-surface series, since it changes files
that series adds) stops IPTS and destroys the HID device from a PM notifier at `PM_SUSPEND_PREPARE`, while processes still run;
an aborted suspend starts it again at `PM_POST_SUSPEND`, and a real one probes it afresh on resume. Device presets come from
`/vendor/etc/iptsd/presets` (external/iptsd `etc/presets`, matched by the `[Device]` vendor and product; the Surface Pro 7 `045E:099F` and Pro 9 `045E:0C52`
presets stop the finger dropping out while swiping, #199, #198); the sample config and then a `.conf` file dropped in `/data/vendor/iptsd` load after them and win, so a device can be tuned without a new
build (options in `/vendor/etc/iptsd/iptsd.conf`). iptsd logs to logcat as `iptsd`.

The touchpad of the Surface Go 2's Type Cover (USB `045e:096f`) starts in mouse mode, and hid-multitouch switches it
to touchpad mode as it binds. The cover sometimes misses that request and stays a plain mouse (a faster pointer, no
tap or two-finger scroll, or a pointer that stops) until it is detached and attached again (linux-surface #305, #238).
`touch/pc-typecover.sh` (Surface Go 2 by DMI product name, from boot, in the `pc_typecover` domain) reads the cover's
`Microsoft Surface Type Cover Mouse` input, which sends no motion in touchpad mode: on motion it binds hid-multitouch to
the touchpad again (the request goes out again, the keyboard stays), and if the motion goes on it reconnects the
cover through the USB device's `authorized`, as detaching it does. Two tries per attach; a fix that held 5 minutes
counts as done. It logs to logcat as `pc-typecover`. `kernel/patches-on-surface/0003-*` gives the cover
`USB_QUIRK_DELAY_INIT`, which linux-surface gives the Surface Go 3 cover (`045e:09b5`) for the same failure (#1059).
A Go 2 can also come with the Go 3 cover (`045e:09b5`, its inputs named `Microsoft Surface Keyboard ...`): the
script watches either one. A cover that lost the request can also answer nothing at all, with no motion to wait
for, so the script connects the cover again once at boot and again after every resume from a sleep that went through (the
count in `/sys/power/suspend_stats/success` grows; a cut-short sleep does not count, because connecting the cover again
made its new keyboard send a key that woke the tablet seconds after it slept, #270), and logs `boot:` or `resumed from sleep:` as `pc-typecover`.
`kernel/patches-on-surface/0004-*` leaves out hid-multitouch's own suspend request for these covers. The cover also never
answers some of the requests hid-multitouch queues as it binds, and usbhid waited 10 s for the queue to empty, failed the
suspend (`usbhid 1-7:1.3: suspend error -5`) and the Surface Go 2 woke up by itself 10 to 15 s after going to sleep:
`kernel/patches/0036-*` drops what is left in that queue for `045e:096f` and `045e:09b5` instead of waiting (#238, #270).

</details>

---

**Related pages:** [Hardware audio (Surface Laptop 7 RT1320, SoundWire)](Audio-and-USB#hardware-audio-and-microphone-support) · [Surface IPU3/IPU6 cameras & QCA6174 Bluetooth](Hardware-Connectivity-and-Cameras) · [Surface Go LTE modem quirks](Hardware-Connectivity-and-Cameras#mobile-data-and-gps) · [Tested Devices](Tested-Devices)
