Sound panel, per-app volume and output routing, bit-perfect USB DAC audio, Studio mic noise cancellation, USB-C/Thunderbolt/USB4 support, and platform audio/microphone hardware notes.

**Contents**

- [Sound output and app volume](#sound-output-and-app-volume)
- [Last audio output](#last-audio-output)
- [Bit-perfect USB audio](#bit-perfect-usb-audio)
- [Studio mic (microphone noise cancellation)](#studio-mic-microphone-noise-cancellation)
- [USB-C ports, Thunderbolt and USB4](#usb-c-ports-thunderbolt-and-usb4)
- [Hardware audio and microphone support](#hardware-audio-and-microphone-support)

---

## Sound output and app volume

Click the **speaker icon** on the desktop status bar (mouse wheel adjusts volume, middle click mutes) or open **Settings > Sound > Sound output and app volume** to control:

- **System output:** switch between speakers, headphones, each HDMI/DisplayPort monitor, USB DACs and Bluetooth.
- **Per-app mixer:** set individual app volume, mute, or route an app to a dedicated output (also supports individual rows per Linux app).
- **Microphones:** select the system microphone, live-test levels, and adjust per-microphone sensitivity from **−12 dB to +24 dB**.
- **Bluetooth speaker mode:** opt-in switch to play phone audio through the PC's speakers.

<details>
<summary>Technical details (<code>PcSound</code>, dynamic audio policy & sensitivity gain)</summary>

The **Sound** panel (`packages/apps/PcSound`) shows where the sound goes and how loud each app is. It opens from
the speaker icon on the desktop status bar (both bar layouts, next to the clipboard button: left or right click or a
long press opens the panel, the mouse wheel steps the volume, a middle click mutes, and the click never opens Quick
Settings), from the **Sound** quick settings tile (offered, no longer in the default tiles), from **Settings > Sound >
Sound output and app volume** and from the intent `org.lineageos.pcsound.action.SOUND_PANEL`. On the desktop layout
Quick Settings no longer shows the volume slider when PcSound is installed. Nothing changes until the person picks something.

- **Output**: the output of the whole system, from Android's system media routes (the same list and the same
  choice as the output switcher): speakers, headphones, each display by its monitor name, USB audio and Bluetooth.
  A pick is kept as described in "Last audio output" below.
- **Apps**: each app that plays, with its volume, mute (click its icon) and its output, "Same as the system" or one
  of its own. The volume is AudioService's per-app level (#654), the same one the volume panel's app sliders set.
  An app's own output is a render mix (`AudioMix`, `ROUTE_FLAG_RENDER`) in one dynamic audio policy that PcSound's
  persistent process registers in the system user: it matches the app's uid and the media, game and unknown
  usages. The rules are kept in that process's device protected storage, so they apply from boot and whenever the
  output comes back; while the output is missing the app plays with the system. An app is not sent to an output
  that shares a stream with the system output (the speaker and headphones of one sound card, two displays, two USB
  devices): the audio policy would move the system's sound with it, so the app follows the system until the system
  output moves elsewhere. With no app rule, no audio policy is registered.
- **Microphone**: "Chosen by Android" or one microphone for the whole system (built-in, headset, USB microphones
  and webcams, Bluetooth for calls, HDMI capture inputs), the preferred device of every capture source apps record
  with (`setPreferredDeviceForCapturePreset`), applied again by PcSound at boot and when it comes back. A **Test
  microphone** button shows its level.
- **Sensitivity**: a slider per microphone, -12 to +24 dB, 0 (unchanged) by default, kept per microphone across
  restarts and reconnects. PcSound writes the gains of the connected microphones to `sys.pc.audio.mic_gain`
  (`pc_audio_settings_prop`, "mic:6,headset:-3,usb2_0:12": the built-in one, the sound card's jack, a USB
  microphone's PCM) and the audio HAL (hardware/interfaces `feature-mic-gain`, `alsa::InputGain`) applies it in
  software as the last stage of a recording, after the #514 level control and the studio mic, with a peak limiter
  so a louder microphone never clips. It applies at once to a recording already running. Bluetooth and HDMI inputs
  have no sensitivity (they are not recorded through the sound card's path).
- Linux apps play through PcWayland, one Android player per container, so they are one row, "Linux apps".

Details and checks: PcSound's README.

</details>

## Last audio output

The output you pick for media (Settings output switcher, quick settings, the Sound panel) is remembered across restarts (#317).
`AudioManagerRouteController` (frameworks/base, `services/core/.../media/`) keeps the wired, USB or display device, by
type and address, in `persist.sys.pc.audio.last_output` (`LastMediaOutput`), and when that device is connected,
at boot (the device callback replays what is already there) or when it is plugged in again, it sets it as the
media strategy's preferred device (`setPreferredDeviceForStrategy`), ahead of the other devices of the same
batch, so a monitor's HDMI sound does not take its place. Picking Bluetooth clears it: the last connected
device is the default route again. No setting: it follows the picks. A device that comes up later than the HDMI
one in a separate callback still takes the output when it is added.

## Bit-perfect USB audio

Enable **Settings > Sound > Audio > Bit-perfect USB audio** (off by default, `persist.sys.pc.audio.usb_bitperfect`) to send music straight to a USB DAC without AudioFlinger mixing or resampling (up to 24-bit/192 kHz or whatever the DAC supports, using hardware DAC volume).

<details>
<summary>Technical details (<code>usb_audio_policy_configuration.xml</code> & USB DAC boot handling)</summary>

Music to a USB DAC can go out unchanged (#317): no AudioFlinger mixing, resampling or volume, at the rate, format
and channels the DAC reports (up to 24 bit / 192 kHz, whatever it supports). `audio/usb_audio_policy_configuration.xml`
is AOSP's USB policy file plus a `usb_device bit-perfect output` mix port (`AUDIO_OUTPUT_FLAG_BIT_PERFECT`, no
profiles: the audio HAL fills them from the connected DAC, as for the normal USB port, and opens the PCM with exactly
the requested rate and format). Apps that know the API use `AudioManager.setPreferredMixerAttributes()` with
`MIXER_BEHAVIOR_BIT_PERFECT`. **Settings > Sound > Audio > Bit-perfect USB audio** (off by default,
`persist.sys.pc.audio.usb_bitperfect`) does the same for every player: our frameworks/av (46cd3fb793) makes the audio
policy give a media track on a USB output the bit-perfect path, with the track's own configuration, when the DAC has
it. It applies from the next track. A player that sends a rate or format the DAC lacks is mixed as usual.
The volume keys never touch the samples of a bit-perfect track: the volume goes to the DAC's own volume control
(`PCM Playback Volume` or similar), as on an iPhone. Our hardware/interfaces (d1785fde9f) makes the audio HAL set that
control by the dB scale the DAC declares, so each step of the volume curve is the attenuation it should be, and
volume 0 also turns off the control's switch when the DAC has one. A DAC without a volume control plays at full
scale. A player that opens its 24-bit tracks as float (Apple Music) is covered
by frameworks/av 03fbd1c851: the DAC's 32-bit format at the track's own rate is used and AudioTrack converts the float samples to
integers as the app writes them (lossless for 24-bit content). That needs the DAC to have 32-bit at that rate;
otherwise the track is mixed as usual.
`dumpsys media.audio_policy` shows the port under the `usb` module and the active choice under "Preferred mixer audio
configuration".

A USB DAC connected while the PC starts is an output from the first boot (#317). `UsbAlsaManager` (frameworks/base)
heard of ALSA cards only from new `/dev/snd` nodes, so at boot it never saw the cards that were already there, and a
USB device whose card was missing at the moment it was reported (`pc-audio.sh` binds the sound cards again while it
moves the analog card to card 0) was dropped until a replug. Now it takes the existing nodes when it starts, pairs a
waiting USB device when its card appears, releases and pairs again a device whose card goes away and comes back (a
driver bound again, maybe with another card number), and on boot completed and each user switch sends AudioService
again a selected USB device the audio system does not list. `pc-audio.sh` no longer unbinds a USB card while it
moves the analog one, so the DAC keeps its number and its PCM. A DAC that probed before the PC's own cards took card 0,
and making room for the analog card unbound its control interface: the streaming interface stayed claimed by the
card that went away, the card that came back had a control and no PCM (`/proc/asound/pcm` without `01-00`), and the
audio policy refused the DAC (`APM failed to make available device ... error=1`) until a replug.
`kernel/modules.options` now loads `snd_usb_audio` with `index=-2` for each card, any free slot but card 0, so a USB
card never holds card 0; and when `pc-audio.sh` binds a USB microphone's card again (#141) it unbinds every interface
the driver holds first, so the new probe takes the streaming ones too.

</details>

## Studio mic (microphone noise cancellation)

Toggle **Studio mic** (from the camera/mic status chip or **Mic noise cancellation** in the volume panel; off by default) to remove keyboard, fan and background noise in real time using RNNoise (`VOICE_COMMUNICATION` and standard recordings; raw `UNPROCESSED`/`VOICE_RECOGNITION` stay untouched).

<details>
<summary>Technical details (<code>NoiseSuppressor</code> & RNNoise)</summary>

The desktop effects' **Studio mic** (the camera and microphone chip's panel in SystemUI, also **Mic noise
cancellation** in the volume panel) takes the background noise off recordings: keyboard, fans, street noise. It is
off by default and is turned on per user from those switches. AOSP only has the switch: SystemUI writes
`Settings.Secure` `desktop-effects-studio-mic` (`1`/`0`) for the current user (user 10 on a PC) and nothing in AOSP
reads it; on Google's devices a closed-source part does the work. Here the audio HAL does it.

- **The engine.** Our hardware/interfaces (`feature-studio-mic`, `audio/aidl/default/alsa/NoiseSuppressor.cpp`) runs
  RNNoise (Xiph.Org, BSD-3-Clause, AOSP's own copy in `external/rnnoise`) on every recording from the primary module
  (built-in microphone, headset microphone, a USB webcam standing for the built-in one) and from the USB module (USB
  microphones and webcams). The channels are mixed to mono, denoised in 10 ms frames at 48 kHz and the result goes to
  every channel; a stream at another rate is resampled to 48 kHz and back. On the built-in microphone it runs after
  the hum filter and level control (#514), so it gets speech at its level. Reads of whole 10 ms frames at 48 kHz add
  no delay; other sizes add 10 ms once. One RNNoise instance per recording, a few percent of one core.
- **Raw recordings are left alone**: `UNPROCESSED` and `VOICE_RECOGNITION` (the CDD wants no noise reduction there),
  as for the #514 processing. Calls (`VOICE_COMMUNICATION`) are denoised.
- **The switch.** The HAL cannot read `Settings.Secure`, so it reads `persist.sys.pc.audio.studio_mic` (`pc_audio_settings_prop`,
  readable by the HAL, set by system_server) on every buffer: turning it on or off applies to a recording that is
  already running. system_server copies the current user's `desktop-effects-studio-mic` into that property when it
  changes and on each user switch (AudioService, frameworks/base). Turning it on in the middle of a recording gives one
  10 ms gap.
- **Building.** `patches/external/rnnoise` adds `librnnoise` to AOSP's `external/rnnoise` (AOSP only built the
  weights WebRTC's voice detector uses) and fixes a deliberate NULL write that `-Werror=null-dereference` refuses. Only
  the `rnnoise_*` calls are exported: the rest has libopus' function names, which another library of the audio HAL's
  process exports.

The log (`logcat -s AHAL_NoiseSuppressor`) says when it turns on or off and, when the recording stops, how many
seconds were denoised. To try it without the switch: `adb shell su -c setprop persist.sys.pc.audio.studio_mic 1`.

</details>

## USB-C ports, Thunderbolt and USB4

- **USB-C roles:** **Settings > Connected devices > USB** displays connected USB-C devices/docks and supports swapping data/power roles when supported by USB PD.
- **Thunderbolt / USB4 PCI tunnels:** off by default for security (**Settings > Connected devices > USB > PCI tunnels**, admin only); authorizes PCIe tunnels only while unlocked.
- **Persistent USB permissions:** "Always allow" is remembered per device fingerprint.

<details>
<summary>Technical details (<code>usb/hal</code>, <code>Usb4Manager</code> & alternate mode priority)</summary>

**USB HAL** (`usb/hal`, `android.hardware.usb-service.pc`, AIDL `android.hardware.usb` V4, on by default): the
USB-C ports Linux lists in `/sys/class/typec` (UCSI through `ucsi_acpi` on most laptops: the firmware does the USB
Power Delivery talk). Each `portN` goes to the framework with its data and power roles (`data_role`, `power_role`),
what is plugged in (`portN-partner`: an analog audio or debug accessory, or the host or device side of the link), the
plug orientation and whether a role can change: a role only when the node lists both choices and the partner speaks
Power Delivery (`supports_usb_power_delivery`), the dual-role mode only when `port_type` shows `[dual]`. With that,
Settings > Connected devices > USB shows a plugged USB-C device or dock and can swap its roles; the HAL writes the
node, reads it back and reports the result. A PC's controllers cannot cut USB data, limit charging or reset a port,
so those calls answer "not supported"; there is no contaminant detection. It follows the kernel's `typec` uevents
(plug, unplug, role change). `rootdir/ueventd.rc` gives group system the three role nodes of `port0` to `port9`
(root-only from the kernel); the binary runs in AOSP's `hal_usb_default` domain.

**Thunderbolt and USB4 authorization** is AOSP's own: `Usb4Manager` in UsbService with the policy engine of
`frameworks/base/libs/usb4` (`libusb4_policies_jni`, already in the image), turned on by the `enable_usb4` and
`enable_usb4_tbt` flag values in vendor/pc/ui. A device behind a Thunderbolt or USB4 port gets its PCIe tunnel
(a dock's Ethernet and USB controllers, an external GPU) only through `/sys/bus/thunderbolt/devices/*/authorized`
on a PC whose firmware sets the security level to `user` or `secure`; with `none`, `dponly`, `usbonly` or `nopcie`
the firmware decides and nothing is written. The **PCI tunnels** switch (Settings > Connected devices > USB, flag
`enable_pci_tunnel_control`, admin users only) starts **off**. On: every Thunderbolt device is authorized (parents
first) while someone is logged in and the screen is unlocked, and each new one on its uevent; a device plugged while
locked waits for the unlock; with nobody logged in, or the switch off again, devices are de-authorized where the
domain allows it. The same engine orders the USB-C alternate modes through `/sys/class/typec/<port>/<mode>/priority`
(USB4, Thunderbolt 3, DisplayPort with the switch on; DisplayPort before Thunderbolt 3 with it off). The switch is
kept in `/data/system_de/0/usb4_manager_prefs.xml`. Per-device approval with remembered devices is not in AOSP's
engine (one switch for all); it is a proposal for SystemUI and `Usb4Manager`.

**Persistent USB permissions** (flag `enable_persistent_usb_device_permissions`): the dialog an app shows to use a
USB device offers "Always allow", kept per user by the device's fingerprint, so the app does not ask again at every
plug.

</details>

## Hardware audio and microphone support

The audio HAL and `pc-audio.sh` / `pc-mixer` include low-latency direct playback (20 ms buffers, float peak limiting at −0.2 dBFS to prevent clipping) and dedicated support for a wide range of PC audio hardware:

| Platform / Hardware | Support Summary |
|---|---|
| **HD Audio (`snd_hda_intel`)** | Analog card promoted to card 0, 3.5 mm headset & desktop front/rear mic jacks, internal DMICs |
| **HDMI & DisplayPort audio** | Each display exposed as a separate output using ELD monitor names |
| **SoundWire / SOF laptops** | Realtek RT711/RT1316/RT1320/RT714 (e.g. Dell Latitude 7320, Surface Laptop 7th Ed) |
| **Intel SOF & AVS Chromebooks** | Gemini/Comet/Jasper Lake (DA7219, RT5682, CS42L42, ES8336) and Sky/Apollo Lake multi-card AVS |
| **AMD ACP laptops & Chromebooks** | Stoney Ridge (2-period DMA), Renoir ES8336, Ryzen DMICs, Steam Deck LCD (`acp5x`) |
| **Bay Trail / Cherry Trail tablets** | Intel SST DSP routing (ES8316, NAU88L24, RT5640, Xiaomi Mi Pad 2 RT5659) |
| **Apple MacBooks (CS4208)** | MacBook Air 6,x/7,x fixups & 12-inch MacBook (`MacBook9,1`/`10,1`) 44.1 kHz TDM amplifier driver |
| **USB audio & webcam mics** | Multi-device USB audio, hotplug tracking and fallback mic on desktops without an internal mic |

<details>
<summary>Audio HAL, playback latency & clipping fixes</summary>

- **Audio**: `pc-audio.sh` makes the first analog card card 0 and raises its levels (by suffix, when a codec's
  controls carry none of the usual names, and it logs the codec's subsystem id, #139); HD Audio capture uses a
  48 kHz stereo profile with the capture unmuted; SOF cards (Surface Pro 7) get their DMIC microphones, and Intel
  AVS cards (Chromebooks) their speaker card and DMIC (#59). Recordings no longer stutter: the audio HAL stopped
  pacing capture like the emulator and reads the sound card one period at a time (our `hardware/interfaces`, #72). An AVS volume control starts at its maximum: the DMIC topology's `DMIC Volume` started at 0 and the
  microphone recorded silence (`kernel/patches/0013`, #59). The kernel skips HD Audio jack events of a codec without a driver, which panicked a PC
  that restarted right after boot (`kernel/patches/0010`, #80).
- **Playback delay and crackle** (#167): playback went through three buffers of 4096 frames in series (the mixer's,
  the audio HAL's pipe and the sound card's), about a third of a second between a GBA emulator and the speaker,
  and the HAL paced the stream like the emulator, which skipped a whole buffer of sound each time AudioFlinger was
  late (`logcat -s AHAL_StreamPrimary` showed `skipping transfer (4096 frames)` hundreds of times while Eden played).
  Our `hardware/interfaces` makes playback write straight to the sound card from the stream's worker (the
  blocking write paces it; nothing is dropped or skipped) and sets the primary output's buffer to 20 ms (1024 frames at
  48 kHz) instead of 85 ms. Capture keeps its pipe and buffer. There is still no fast (`FAST`/`RAW`) or MMAP output:
  the policy has only the primary output, so AudioFlinger logs `mismatch between requested flags` for Oboe/AAudio
  low-latency streams and serves them from the normal mixer. A second output on the same HDA PCM would need the HAL to
  mix, so it is not offered yet.
- Two loud sounds at once no longer crackle (#585: TalkBack's speech over its earcons or a notification). The primary
  output is offered in float first, so AudioFlinger hands its mix to the HAL with headroom over full scale, and the HAL
  (our `hardware/interfaces`) limits a float stream's peaks to -0.2 dBFS before writing the
  PCM in its own format, instead of the 16-bit format clipping every sample above full scale.
- Clicks right after speech with other sounds playing (#603: games for the blind, TalkBack over a game) are gone. The
  sound card's playback buffer held exactly one 20 ms buffer of AudioFlinger's, and when a track has nothing ready (TTS
  at the end of each sentence) AudioFlinger waits a whole buffer before writing the mix, so the card ran dry and
  restarted. The HAL (our `hardware/interfaces`) opens a built-in playback PCM with two of the
  stream's buffers (2048 frames in 4 periods of 512 at 48 kHz), 20 ms more delay. The HAL logs one `playback:` line
  per stream (`logcat -s AHAL_StreamAlsaMonoPipe`) with its writes, the lowest fill and the underruns.

</details>

<details>
<summary>Platform, codec, Chromebook, AMD, Steam Deck, USB & HDMI audio notes</summary>

SoundWire laptops (SOF with Realtek RT711, RT1316 and RT714, such as the Dell Latitude 7320 Detachable, #162) get
their sound card last: the machine driver loads seconds after the controller, once the codecs are in, and the card
used to appear after `pc-audio.sh` had given up, so no level was ever set. The script now waits (40 s at most)
for a bound SOF controller that has no card yet. That check asked `ls` for the card right under the controller and
under its machine driver at once, and `ls` fails when one of them is missing: the card is always under the machine
driver, so every SOF PC waited the whole 40 s before its levels and PCMs were set, and on a laptop whose NVIDIA HDMI
audio was card 0 meanwhile (an ASUS Vivobook K6502HC, #552) nothing played for the first 45 s. Each path ls prints
now counts as the card. The card has the headset jack ("Jack Out") on PCM 0 and the
speakers ("Speaker") on another PCM, while the audio HAL opens device 0: `pc-audio.sh` sets
`vendor.audio.speaker.alsa` (`CARD_0_DEV_2`) and the audio HAL (`hardware/interfaces` fork) opens that PCM for the speaker output.
`pc-mixer` also turns on the card's `Speaker Switch`, `Headphone Switch`, the amplifier's `DAC Switch` and the
headset microphone's capture switches, which start off (on Linux the sof-soundwire UCM profile does it).
Android has no wired headphone output on this card, so the jack plays nothing while the speaker output is routed.
The 20261206-2300 logs (#162) showed the speakers still silent with no `vendor.audio.speaker.alsa` set: SOF names its
PCMs `Speaker (*)` (the suffix of a dynamic PCM) in `/proc/asound/pcm`, and `pc-audio.sh` looked for `Speaker` only, so the
HAL kept opening the jack's PCM 0 (the DMIC lookup had the same exact match and now accepts the suffix too). `pc-mixer` also
selects the RT1316 amplifier's `RX Channel Select` as the UCM profile does: `L,R` for a single amplifier (the mono topology),
`L,L` and `R,R` for a pair.

The Surface Laptop for Business 7th Edition with Intel (Lunar Lake, #562) had no sound card at all. Its BIOS declares the
RT1320 amplifier twice on SoundWire link 0, once per class id the part may report (`0x000030025d132000` and
`...132001`), and only one of them attaches. SOF built the default machine from ACPI with both, their two `SmartMic`
endpoints made two DAI links named `SDW0-Capture-SmartMic`, and the card failed with `-EEXIST`. `kernel/patches/0094`
leaves out such an alias (same link, version, manufacturer, part and unique id, another class) when it has not
attached and the other one has, waiting up to 2 s for the other to attach.
With the card up the speakers were still silent and the microphones recorded nothing (20261225-1604 logs, #562 and
#628). The RT1320 is an SDCA amplifier: its outputs are the switches `OT23 L` and `OT23 R` (no `DAC Switch`), and
the laptop's built-in microphones are its microphone function, behind `FU Capture Switch`. All three start off,
so the amplifier's DAPM path never powered and the microphone stayed muted. `pc-mixer` turns them on, as the
sof-soundwire UCM profile does, and picks `RX Channel Select` for any SoundWire amplifier named `<codec>-<n>`
(RT1308, RT1316, RT1318, RT1320): the surviving amplifier here is `rt1320-2`, still a single one, so it gets `L,R`.
The microphone function records on PCM 4, `Microphone`, and `pc-audio.sh` now hands that PCM to the HAL
(`vendor.audio.mic.alsa`), which used to open capture device 0, a PCM this card does not have.

Chromebooks with a SOF card and an I2S headset codec (Gemini Lake, Comet Lake and Jasper Lake boards with a DA7219 or
an RT5682, such as the Lenovo Chromebook 500e Gen 2, #555) have the speakers on PCM 0 ("Speakers") and the headset jack on
a PCM of its own ("Headset", device 1, playback and capture). The jack was detected and Android routed to the wired
headset, but the HAL opened device 0, so the sound stayed on the speakers and a headset microphone opened a capture
device 0 that does not exist. `pc-audio.sh` sets `vendor.audio.headset.alsa` and `vendor.audio.headset_mic.alsa`
(`CARD_0_DEV_1`; a SoundWire card's "Jack In" capture PCM too) and the HAL in the `hardware/interfaces` fork opens them
for the wired headset, the headphones and the headset microphone. A DA7219 also comes out of its reset with the DAC
muted and off the output mixers and the microphone path muted: `pc-mixer` sets the HiFi verb of its UCM profile
(digital levels at 0 dB, DAC to the output filters, microphone, input mixer and ADC on, both recording channels from
the ADC), without the jack pins, which the machine driver's jack drives. A CS42L42 (`sof-cs42l42`, a Dell Chromebook
3110, #568) comes out of its reset with its headphone `Mixer Volume` at the mute step, so the headphones stayed silent
with the jack detected: `pc-mixer` sets it to 0 dB and applies its UCM profile's DAC high-pass filter and headset
microphone level (`ADC Volume` +12 dB with `ADC Boost Switch`).

Intel AVS Chromebooks (Sky Lake to Apollo Lake) have a card per codec: the speaker amplifiers (`Built-in Speakers`:
MAX98357A, SSM4567) and the headset codec (`Headset`: DA7219, NAU8825) are separate cards, and `pc-audio.sh` makes the
first of them card 0. With a NAU8825 as card 0 and SSM4567 amplifiers as card 3 (#578) the speakers stayed silent,
and with the speakers as card 0 (#59) the headset had no PCM. A speaker or headset PCM that card 0 lacks is now taken
from the other AVS card (`vendor.audio.speaker.alsa`, `vendor.audio.headset.alsa`, `vendor.audio.headset_mic.alsa` as
`CARD_<n>_DEV_<m>`), and `pc-mixer` sets that card's levels too. The SSM4567 amplifiers get their UCM profile's
settings: boost, DAC filter and low-power mode on, speaker pins on, the amplifier at +10.875 dB and the topology's
`DSP Volume` at about -8 dB.

AMD Stoney Ridge Chromebooks (the ACP with a DA7219 or an RT5682 and a MAX98357A, such as the Acer Chromebook Spin 311,
#604) had only the HDMI card. The ACP's I2S controllers are platform devices named `designware-i2s`, and their module
answers to `platform:designware_i2s`: Linux's modprobe takes `-` and `_` in an alias as the same character, ueventd
compares them as written, so the I2S never got its driver and the machine driver waited for it forever. `pc-drivers.sh`
now loads the module of any unbound platform, I2C or SPI device whose name matches an alias once `-` and `_` are
swapped. The card (`acpd7219m98357`) then becomes card 0, and `pc-audio.sh` publishes its PCMs as the card's UCM
profile has them: the speakers on `HiFi Playback` (device 2; device 1 on a Picasso `acp3xalc5682m98357`), the headset
microphone on `Capture da7219-hifi-1` (or `rt5682-aif1`), and the built-in microphones on `DMIC1 Capture` (device 4).
With the card found, nothing played yet (#671): the HAL opens a built-in PCM with its buffer in 4 periods, and the
Stoney ACP's DMA takes exactly 2 periods of 1 to 4 KiB, 8 KiB in all, so `hw_params` failed, the primary output went to
its error state and refused every write after it. The HAL (our `hardware/interfaces`) now reads the PCM's period and
buffer limits before it opens it and keeps the period count and size within them (2 periods of 1024 frames here, the
same 2048 frames). A PCM that takes the usual configuration keeps it.

Bay Trail and Cherry Trail boards (the Atom's SST DSP, such as the Chuwi Hi12 with an ES8316, #328) have a mixer inside the DSP
and the kernel leaves its routes off, so the HAL's PCM 0 failed with "no backend DAIs enabled" and nothing played. `pc-mixer`
now turns on the DSP's media, `pcm0` and `codec_out0` routes and sets the levels of the ES8316, or of the NAU88L24 (`chtnau8824`, a Mobile Demand Flex10A, #294: speaker mixer, `Ext Spk Switch`, microphone), or of the RT5640 (`bytcr-rt5640`,
an ASUS T100TA, #350: DAC, speaker and headphone mixers, IN1 microphone), as the bytcr, bytcht-es8316, chtnau8824 and rt5640 UCM
profiles do. It runs only on a card that has the DSP's `media0_in Gain 0 Switch`.

The Xiaomi Mi Pad 2 (Cherry Trail, #579) has a Realtek RT5659 codec and two NXP TFA9890 speaker amplifiers, and no
machine driver for them existed: the DSP fell back to the nocodec card and nothing played. The codec did not even
answer on I2C ("Device with ID register 0 is not rt5659"): an LDO behind a GPIO powers it, and the ACPI tables name
neither that GPIO nor its reset line. `kernel/patches/0113` adds the `cht-bsw-rt5659` machine driver, from the board's
xiaomi-latte-dev Linux port (Qs315490, GPL-2.0, itself from Intel's `cht_bsw_rt5672.c`): SSP2 to the codec's AIF1, the
codec's AIF2 to the two amplifiers (Left and Right), the headset jack on JD3, the internal microphones on IN3 and IN4.
Before the card binds it maps the codec's `ldo1-en` and `reset` GPIOs (on DMI match), gives it its jack detection
source, probes it again, and creates the amplifiers' I2C clients from the codec's ACPI node (or their own NXP9890 nodes
in the firmware's Android mode). `patches-on-surface/0011` matches the codec to that card ahead of nocodec, `0111`
lets `tfa989x` bind on a board without a device tree (it runs the amplifiers with their DSP bypassed, so no firmware is
needed), and `0112` keeps the RT5659 from queuing its jack work when it has no jack detection source. `pc-mixer` sets
the board's UCM profile: the codec's DAC mix out of AIF2 to the amplifiers, one channel each, the headphone outputs
unmuted, the DSP's `codec_out0` at -14.4 dB, the internal microphones to ADC1, and the headset microphone while the
headset jack is in. The speakers go off while headphones are in (the machine driver). `pc-audio.sh` also waits for the
card of an SST DSP that has none yet, as for SOF.

The Lenovo Chromebook 500e Gen 3 (Google Boten, Jasper Lake, SOF with RT5682 and RT1015, #197) has no NHLT table either,
and its capture PCMs are `DMIC (*)` (device 5, 48 kHz) and `DMIC16kHz (*)` (device 6, 16 kHz only). With
`vendor.audio.mic.alsa` set by hand the HAL still failed with `cannot set hw params: Invalid argument`: the topology's
DMIC PCMs take two channels at least (and only some formats), and the HAL opened the PCM with exactly what the recording
stream asks for, a single channel. The audio HAL (`hardware/interfaces` fork) reads the PCM's parameters (`pcm_params_get`) before opening
a built-in capture PCM and uses the closest format and channel count it takes, then converts to the stream's in the capture
thread (S16/S24/S32/float, extra microphones dropped, mono as the mean of the first two). The sample rate is never changed:
the 48 kHz `DMIC (*)` is the one `pc-audio.sh` publishes (the 16 kHz one does not match the lookup). No kernel option is
needed: the Jasper Lake machine driver does not use the DMIC count of the NHLT table to pick its topology.

The Bmax Y11 Plus (Jasper Lake, SOF with an ES8336, #458) had no sound card on most boots: `pc-audio.sh` waited its 40 s
for the SOF controller's card and gave up. SOF probes the HD Audio bus while its PCI driver binds and asks for the HDMI
codec's driver through `rootdir/pc-modprobe.sh`, which cannot run before apexd-bootstrap has activated the runtime APEX.
On a fast boot SOF got there first, dropped the i915 HDMI codec ("codec #2 probe error, ret: -2", "no hda codecs found!"),
ueventd loaded `snd_hda_codec_intelhdmi` 0.6 s too late, and the `sof_es8336` machine driver waited for the HDMI codec
(`ehdaudio0D2`) forever. `kernel/modules.options` now makes ueventd load `snd_hda_codec_intelhdmi` before every SOF PCI
front-end with an HD Audio bus (`softdep pre:` lines, skl to nvl), so the codec binds as soon as SOF registers it.
The kernel patch `0070` also gives `sof_es8336` the dummy codec for its HDMI links when SOF found no HDMI codec, as
`sof_pcm512x` already does, so the card still comes up (speaker, headphones, microphone, no HDMI audio) if the codec is
ever missing.

On the same board the speakers went silent whenever a stream stopped and a new one started within a few seconds: a track
or video change, a pause and play, a window over the player, the switch back from the headphone jack. `sof_es8336` turns
the speaker amplifier off when playback stops and back on only when DAPM powers the speaker path up, but DAPM keeps that
path powered for 5 s after the PCM closes, and the audio HAL closes it as soon as the last track goes. A stream reopened
in those 5 s played with the amplifier off. The kernel patch `0081` turns it back on when playback starts while the path
is still powered, after the same 70 ms the driver waits on power up.

AMD Renoir laptops with an ES8336 on the ACP (`acp3x-es83xx`, the Huawei MateBooks with Ryzen, such as the MateBook 14
KLVL-WXX9, #632) had only the HDMI card. The GPU's HDMI controller took card 0, so `pc-audio.sh` bound the ES8336 card again
to make it card 0, and the second bind failed: the machine driver never gave back the speaker and headphone enable GPIOs
it took from the codec ("could not get speakers-enable GPIO", "devm_snd_soc_register_card(acp3x-es83xx) failed: -16"),
nor the jack ("Unbalanced enable for IRQ"). The kernel patch `0046` gives its link an exit that takes the jack back,
puts both GPIOs and drops the ACPI GPIO mapping, so the card comes back as card 0. `pc-audio.sh` now logs a card that
does not come back after it binds it again.

The same race hit legacy HD Audio (`snd_hda_intel`) once that HDMI codec driver loaded early: on a Dell Precision 3560
(Tiger Lake, Realtek ALC3204, #506) i915 bound the controller while apexd-bootstrap was still running (it took 2.3 s on
the first starts after an update), the HDMI codec bound, the Realtek codec's request failed, and the kernel kept the
card with HDMI alone ("hdaudioC0D0: Unable to configure, disabling"). The audio HAL then failed to open PCM 0 ("cannot
open device (0) for card (0)") and nothing played. `pc-audio.sh` already probed a controller again when it had no card;
it now also does when its card lost a codec (the codec file is still in `/proc/asound/cardN`, its `hdaudioCNDM` device
under the controller is gone), so the Realtek codec binds once the module loader works.

AMD laptops (Ryzen with the ACP, such as the Lenovo IdeaPad 5 14ALC05 #303 and the ASUS Vivobook Go 15 #292) have the
speakers on the HD Audio card and the built-in digital microphone on a card of its own (`acp`, `acp6x`, `acp63`) with a
capture PCM only, named `DMIC capture dmic-hifi-0`. The audio HAL opened card 0's analog capture (the jack's), which
records nothing. `pc-audio.sh` now also takes, after the exact `DMIC` names above, the capture PCM of any non-USB card whose
id has `dmic` or `pdm` in it, and publishes it as `vendor.audio.mic.alsa` (`CARD_2_DEV_0`); playback stays on card 0.
No kernel option and no card reordering is needed.
A card found by that name alone is set aside when card 0's HD Audio codec declares a fixed microphone pin
(`[Fixed] Mic` in its codec file): the microphone then stays on card 0 (#650). On ACP 7 the kernel makes the
`acppdmmach` card from the firmware's `_WOV` alone, and Lenovo's firmware returns 1 there even on laptops whose
microphone is on the codec (Lenovo IdeaPad Slim 5 14AGP11, Conexant SN6140, where the ACP card recorded silence). The
ACP laptops above have no fixed microphone pin on their codec and keep the ACP card.

A headset in the 3.5 mm jack (#292) was never seen: a PC has no `/sys/class/switch/h2w`, `WiredAccessoryManager` logged
"This kernel does not have wired headset support" and every recording used the built-in microphone. The kernel does report
the jack as input devices (`SW_HEADPHONE_INSERT`, `SW_MICROPHONE_INSERT`), so `PcDesktopFrameworkOverlay` (vendor/pc/ui) sets
`config_useDevInputEventForAudioJack`. `primary_audio_policy_configuration.xml` has the matching `Wired Headset`,
`Wired Headphones` and `Wired Headset Mic` device ports and routes, and the audio HAL (`hardware/interfaces` fork) lets the primary module
connect them (they are the card's analog PCM, card 0 device 0, as the stream opens it by default). A display's HDMI or
DisplayPort jack is also an input device (line out and video out together): `WiredAccessoryManager` ignores those two switches,
because `HdmiAudioJackObserver` connects displays with the PCM as their address.

A desktop codec with a front and a rear microphone jack and a line in (a Realtek ALC897, #342) records through one
converter, and its `Input Source` enum (`Rear Mic`, `Front Mic`, `Line`) picks the jack. The kernel switches that
source by itself only when every input is a microphone (hda_generic's auto-mic, which a line in turns off), so it stayed
on `Rear Mic` and a microphone in the front jack recorded silence. `pc-audio.sh` now runs `pc-mixer 0 jacks`, which
follows the `<item> Jack` control of each microphone item of an `Input Source` or `Capture Source` enum on the card's
control events: the source becomes the microphone plugged in, the one plugged in last when both are (the front one
when both are in at boot), the other one still in when the one in use is pulled, and the source it found at the start
when none is left. Every source enum of that name gets the item (one per capture converter); the line in is never
picked by itself. A card without such an enum, or whose microphone items have no jack control (laptops with auto-mic,
SOF, USB), is left as it was and the command returns at once. Both microphones stay one Android input (the card's
PCM 0, `Built-In Mic` or `Wired Headset Mic`): the AIDL audio HAL maps a device only to a card and a PCM, with no mixer
setting per device, so offering them as two inputs would need new HAL code. Based on PR #342 by WANID01, which
selected `Front Mic` on every input stream from the HAL.

A front microphone jack can have no presence detection (a Realtek ALC662 rev1: its pin default has
`Misc = NO_PRESENCE`, so the kernel makes no `Front Mic Jack`). `pc-mixer 0 jacks` followed only the rear microphone,
which stayed out, and the source stayed on `Rear Mic`: a microphone in the front jack recorded silence in Android and in
Linux apps. On a card with no internal microphone, a microphone item without a jack control (the front one when there
are several, never `Headset Mic` or `Headphone Mic`) is now the source while no followed jack is in, at the start and
when the one in use is pulled; a microphone plugged into a detected jack still takes over. The log says
`no microphone jack is in: Front Mic, which has no presence detection`. A card with an `Internal Mic` item is left as
before, so laptops keep their internal microphone while nothing is plugged in.

A laptop's headset jack is not a microphone jack of its own (#387: a Dell with an ALC3235, a Realtek ALC293). Its
`Capture Source` has `Headphone Mic`, which is the headphone pin used as an input, and `Headphone Mic Jack` is the
headphone jack's own detection. `pc-mixer` selected `Headphone Mic` whenever headphones went in, which puts the Realtek
driver's headset mode in MIC: the headphone pin turns into an input and the speakers lose their auto-mute, so the sound
came out of the speakers and the headphones together, or, after the codec woke up again, out of neither. `Headphone Mic`
is now never selected. When the headphone jack is in, the source becomes `Headset Mic` (the driver's headset mode, where
the headphone pin stays an output and the speakers are muted), and on a codec without that item the jack is not
followed. The front and rear microphone jacks work as before.

An HD Audio laptop whose internal microphone is a DMIC (a codec pin `[Fixed] Mic` with `Conn = Digital`: a Dell
Latitude 5290 2-in-1's Realtek ALC3253, #517) recorded with static. `pc-mixer` raises every capture level to its top, and
on a DMIC the converter's `Capture Volume` is the only gain of the path: its top is +30 dB on the ALC225 family. On such a
card `Capture Volume` now gets +12 dB, the value `alsactl init` gives it on Linux, read from the control's dB scale
(75 % of the range, alsactl's fallback, when the control has none). A card with an analog microphone keeps the top level.

The Lenovo Chromebook 500e Gen 2 (Phaser360, SOF `sof-glkda7219max`, #514) recorded too quietly to be heard back. The audio
HAL logs each capture channel's peak, offset and sound when a recording ends, and the log showed real sound on the two
channels a recording keeps (equal, no offset, nothing cancelling in the mono mix) at about -43 dBFS RMS. The Gemini Lake
Chromebook topologies (`sof-glk-da7219`, `sof-glk-da7219-kwd`, `sof-glk-cs42l42`) record the DMIC through pipeline 4, and
that pipeline's `PGA4.0 4 Master Capture Volume` is the path's only gain, which the kernel starts at 0 dB. On a card whose
device 99 is the `DMIC` capture PCM, `pc-mixer` sets it to +12 dB, as on an HD Audio DMIC.

Even at +12 dB its speech came in at about -52 dBFS RMS over a -70 dBFS floor, under a steady 111/120 Hz hum at -37 dBFS,
while close speech or a tap on the chassis reached 0 dBFS, so more fixed gain would clip. The audio HAL now processes
every recording from a built-in microphone (the policy's built-in mic, not a headset, USB or Bluetooth one, and not a
desktop's USB webcam standing in for it): a high-pass filter (6th order elliptic, flat from 150 Hz, at least 50 dB down
at 125 Hz and below), a level control that brings speech towards -20 dBFS with 0 to +30 dB of gain, and a peak limiter.
The gain only moves on sound 10 dB over the noise floor, so silence does not pump it up; it rises at 10 dB/s, falls at
20 dB/s, faster on sustained peaks, and the next recording starts where the last one ended. A recording that asks for
raw sound (`UNPROCESSED`, or `VOICE_RECOGNITION`, which the CDD wants without gain control) gets the microphone as it is.
The log (`AHAL_StreamPrimary`) says what is applied when the microphone opens, the gain, speech level and floor every
30 s, and a summary when it closes (hardware/interfaces `primary/BuiltInMicProcessor.cpp`).

The Steam Deck LCD (acp5x card: NAU8821 headset codec, two CS35L41 speaker amplifiers, #434) gets its UCM profile's
settings from `pc-mixer`: each amplifier's DSP plays one channel, and the DSP firmware is preloaded. If the firmware
does not load (no `Left DSP1 ...`/`Right DSP1 ...` coefficient controls within 5 s), both amplifiers go back to
`PCM Source` = `ASP`, mono but not silent, and the log says `speaker DSP did not start`. On the NAU8821 `DMIC Enable`
moves the ADC's input to the internal microphone, so `pc-mixer 0 jacks` follows `Headset Mic Jack` as the profile's
Mic and Headset devices do: with a headset in, `Int Mic Switch` and `DMIC Enable Switch` go off and
`Headset Mic Switch` on; with it out, the other way round. Plain headphones keep the internal microphone.

A desktop has no internal microphone, and a USB webcam's is the only one (#141). The Sonix onn. 4K Webcam (3938:1390)
registered no capture PCM, so `0019` gives it a quirk (mixer errors ignored, and the new `SKIP_VALIDATION` flag, which
accepts its descriptors as the `skip_validation` module parameter would, for this device only), and
`kernel/modules.options` sets `skip_validation=1 ignore_ctl_error=1` on `snd_usb_audio` as a second way in (the manual
reload that worked passed exactly these two; its `quirk_flags=0x39381390:0x400` was not a valid value and was ignored).
The onboard codec of a desktop still shows capture PCMs for its empty jacks, so `pc-audio.sh` looks at the codec's pins:
with no pin that is a soldered-in Mic (`[Fixed]` or `[Both]` in `Pin Default`) and no DMIC, it offers the first USB card
(found by its `usbid`, not by its name) that has a capture PCM as `vendor.audio.mic.alsa`. A USB card that probed
without a capture PCM goes through three steps, one every 2 s, each after writing the device's quirks to the driver's
`quirk_flags` parameter (the `USB_AUDIO_QUIRKS` table at the top of that part of `pc-audio.sh`, `VID:PID:flag|flag`, so
another webcam is one more entry; `skip_validation` and `ignore_ctl_error` are read-only once the module is loaded, and
`quirk_flags` is the one that can still be written): its interface is bound to the driver again, then the USB device is
authorized again (`authorized` 0 then 1), then `snd_usb_audio` is loaded again with `skip_validation=1 ignore_ctl_error=1`
(a module in use stays). The log line of each step shows the module's `skip_validation` value, and the script looks
again for two minutes, so a webcam that probes late is found; all of it runs in the background before the script
settles the card's levels. A laptop with an internal microphone keeps it.

A desktop that records from USB keeps following its cards after those two minutes (#335): `inotifyd` watches
`/dev/snd`, and once the nodes have settled (3 s without a change) the microphone is picked again, so a USB
microphone behind a monitor's KVM hub that comes back as another card is found again, and the property never points
at a card that only plays (a USB DAC has no capture PCM). The microphone in use stays while no better one is there;
a device that plays nothing and is also a keyboard or a mouse (an HID boot keyboard or mouse interface, or an input
device with relative axes: a TV remote's voice search microphone) ranks below a microphone, a webcam or a headset.
With no USB microphone left the property is cleared (card 0's default). A new microphone starts the audio HAL again
(`ctl.restart vendor.audio-hal-aidl`, audioserver follows), because a recording that stays open (a hotword) keeps
the PCM it started on; a new stream reads the property at its start anyway (`hardware/interfaces` fork).

Android's own USB audio path runs in its multi-device mode (`ro.audio.multi_usb_mode=true`, `device.mk`):
`UsbAlsaManager` keeps one USB output and one USB input, each the last one plugged in of its kind, instead of a single
USB device for both. Before, an input-only device plugged in after a USB DAC (a microphone, a remote's voice search)
took the only slot, and the DAC was gone from the outputs (#335). In `frameworks/base` an input-only device that is also
a boot keyboard or mouse (a TV remote's voice search microphone) goes below the other USB input devices and is not
selected while one of them is attached, so it does not take the input from a USB microphone.

A display's sound (HDMI and DisplayPort, #250) is an output of its own. The kernel has an `HDMI/DP,pcm=N Jack` control
for each display output (on the HD Audio card on Intel and SOF, on the GPU's card on AMD and NVIDIA), on while a display
that takes sound is connected, but no switch or extcon, so Android never heard of it. `HdmiAudioJackObserver` in
`frameworks/base` (started by `WiredAccessoryManager`, its jack reads in JNI) watches those controls on every card and
connects `AUDIO_DEVICE_OUT_HDMI` while one is on, with the jack's PCM as its address (`CARD_0_DEV_3`) and the monitor name
from the display's ELD as its name. Every display with sound is an output of its own (frameworks/base
`feature-audio-outputs`; before it only the display connected last was), so each monitor can be picked by name; the
display connected last plays unless another one is picked, and of the displays on at boot the first card's first one. A change counts once it has held
1.5 s, so a mode change (resolution, refresh rate) does not stop the media playing on the display. The policy's primary
module has an `HDMI Out` device port and a dynamic `hdmi output` mix port, and the audio HAL (`hardware/interfaces` fork) gives it the
display's formats from the ELD control of that PCM: 16-bit LPCM, stereo plus 5.1 and 7.1 when the display takes them, its
sample rates up to 48 kHz. `StreamPrimary` opens the PCM named by the address. Media goes to the display when it is
connected (Android's rule for a wired output); the output picker lists it with the display's name.

The converter that feeds a display stays silent until the PCM's `IEC958 Playback Switch` is on (the PCM opens, the
frames advance, and nothing reaches the display: #283, a Steam Deck's USB-C monitor). `pc-audio.sh` turns that switch
on for every display PCM of every card, at boot and again whenever a codec's driver changes (`pc-mixer CARD digital` on
the cards other than card 0, whose full run does it too).

On an HD Audio card `pc-mixer` writes each level and switch twice, a neighbouring value first and the target after it.
The kernel keeps the codec's amplifier values in a cache and skips the write when the value is already there, so a
codec that lost its gain while the cache kept it (#322: a Huawei MateBook's ALC298 speaker silent, with the control
reading full level) never got the verb. The first write only moves a level by one step.

</details>

<details>
<summary>Apple MacBook Cirrus CS4208 audio notes</summary>

- **Apple Cirrus CS4208 sound (MacBook Air 7,2)** ([#161](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/161),
  ✅ confirmed): Apple's EFI writes the codec's subsystem id and pin layout at power-on, and the kernel tells a Mac
  by that id. `pc-audio.sh` binds the controller again to make it card 0; the codec idled in between, was powered
  down and came back with the chip's own values (`Subsystem Id: 0x10134208`, four speaker pins): no fixup, the
  speaker amplifier (GPIO0) off, stereo and the microphone on unwired pins. `pc-audio.sh` now keeps the codecs
  powered (`snd_hda_intel` `power_save` 0) from the probe until the cards are in place, then restores it. As a
  second guard, `kernel/patches/0028` picks the fixup from DMI when the codec matched none: `mba6` on the MacBook
  Air 6,x and 7,x, GPIO0 on any other Mac.
- **Apple Cirrus CS4208 sound (12-inch MacBook, MacBook9,1 and MacBook10,1)** ([#678](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/678),
  not confirmed): the speakers play through a TDM amplifier behind the codec's digital converter, which mainline
  never sets up, so only the headphones worked. `kernel/patches/0120` builds the community driver
  [macbook12-audio-driver](https://github.com/leifliddy/macbook12-audio-driver) into `snd_hda_codec_cs420x`, from our
  fork ([mateusseiboth/macbook12-audio-driver](https://github.com/mateusseiboth/macbook12-audio-driver), branch
  `lineage-pc`): the codec setup traced from macOS, speakers and headphones on their own converters with the
  stream moved when the jack changes, the setup put back after sleep, and the headset microphone and remote buttons.
  It runs only when DMI says MacBook9,1 or MacBook10,1; every other Cirrus codec and Mac keeps the mainline driver.
  The amplifier plays at 44.1 kHz only (48 kHz adds spurious tones), so on those two models `rootdir/pc-audio-policy.sh`
  (init.pc.rc, post-fs) binds `audio/primary_audio_policy_configuration_44k1.xml` over the default policy: the
  primary output, speaker and wired headset list 44100 alone and AudioFlinger resamples.

</details>
