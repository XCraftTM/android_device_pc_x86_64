ACPI battery health reporting, Power HAL profiles, cooling/fan curves, charge limits and adaptive charging, and CachyOS-inspired memory and scheduler kernel tuning.

**Contents**

- [Battery](#battery)
- [Power](#power)
- [Kernel tuning](#kernel-tuning)

---

## Battery

The custom ACPI health HAL (`health/`) polls battery status every minute while awake (without waking a sleeping PC on AC), computes accurate capacity from energy/power gauges, reports **temperature, cycle count and state of health**, and prevents spurious 0%-battery shutdowns while plugged into AC.

<details>
<summary>Technical details (<code>health/</code> HAL, thermal sensors & PowerStats fix)</summary>

`android.hardware.health-service.pc` (`health/`) is AOSP's default health HAL with two changes for ACPI
batteries. It reads the battery every minute while the PC is awake (a timer that does not wake it from
sleep): many laptops' firmware sends no event when the charge changes, and the level stayed up to 10
minutes behind. For batteries that report energy and power only (`energy_now`, `power_now`), it works out
the charge and the current with the battery's voltage, so Settings and battery usage see the real
capacity instead of a few mAh.
On AC the HAL arms no wake alarm: AOSP's health loop woke the PC from sleep every 60 s while a charger was
online, so a PC on the mains woke up seconds after it went to sleep (#323). On battery the 10 minute check
during sleep stays.
A PC on the mains never shuts down for a low battery: a worn out battery that reads 0% and not charging
only shows the level (BatteryService, #284). The HAL has its own sepolicy for `/sys/class/power_supply`.

**Temperature, cycle count and state of health** (`health/battery_pack.cpp`), filled where AOSP's reader finds no file
for them, so Settings, `dumpsys battery` and apps (`BatteryManager`) see them:

- Temperature: ACPI batteries have no `temp` file. The HAL takes a sensor named for the battery: a thermal zone whose
  `type` is `battery`, `battery_therm`, `bat`, `batt`, `BAT0`, `TBAT` or `bat_therm` (any case), else an hwmon input whose
  `tempN_label` says so (ChromeOS EC). Only such names, and only readings from -20 to 80 degrees: Android shuts the PC
  down when the battery reads 68 degrees (`config_shutdownBatteryTemperature`), so a CPU or skin sensor must never pass
  for the battery. Without one the temperature stays 0, as before. Sepolicy: `sysfs_thermal` for the health HAL.
- Cycle count: `cycle_count` of each pack, the highest one when the PC has two (AOSP reads only the first battery);
  ACPI's `-1` (unknown) and `0` count as none.
- State of health (`BatteryHealthData.batteryStateOfHealth`, `BatteryManager.BATTERY_PROPERTY_STATE_OF_HEALTH`): what the
  packs hold when full against their design, `energy_full` / `energy_full_design` (or the `charge_` pair), summed over the
  packs and capped at 100%. `batteryHealth` itself is left as the firmware reports it.
- `vendor.pc.battery.pack.N.cycle_count` joins the per pack readings for Settings.

Battery usage counts CPU time per frequency step of every cpufreq policy. A PC whose firmware turns Intel
Speed Shift (HWP) off runs on acpi-cpufreq, with one policy per CPU and 16 or more P-states each, so a 20
thread Raptor Lake has more than 255 steps. AOSP stored those counts with a one byte length and system_server
died five seconds after every start, so the boot animation never ended (#533). Our frameworks/base writes
such a descriptor with its lengths as ints (PowerStats parcel version 3, only when a length is over 255) and
reads both versions; the native reader counts the steps in 32 bits.

</details>

## Power

Configured in **Settings > System > Power** (all knobs are optional and skip hardware that doesn't expose them):

| Feature | Setting / Property | Summary |
|---|---|---|
| **Power profiles** | `persist.sys.pc.power.profile` (+ optional `profile_battery`) | `saving`, `balanced` (default), `performance`; Intel hybrid P/E-core EPP & ACPI platform profiles |
| **Battery auto-tuning** | Automatic on battery | USB autosuspend (safe allowlist), SATA DIPM, HDA power save, PCI runtime PM, AMD adaptive backlight (ABM), Intel HWP/C1 tuning |
| **Intel GPU cap** | Automatic per profile | Caps Intel GPU max frequency (75% saving/battery, 82% saving/AC, 90% balanced/battery, 100% otherwise) |
| **Charge limit** | `persist.sys.pc.power.charge_limit` | Battery charge threshold (ThinkPad, Dell, Huawei, IdeaPad conservation mode, etc.) |
| **Adaptive charging** | `persist.sys.pc.power.adaptive_charging` (opt-in) | Learns daily plug-in habits locally, holds at 80% and finishes to 100% before expected unplug |
| **CPU & cooling** | `turbo`, `cstates`, `pl1_*` / `pl2_*` | Toggle Turbo boost, cap C-states (`all`/`light`/`shallow`), set PL1/PL2 watt limits (ASUS / Intel RAPL) |
| **Fan control** | `persist.sys.pc.power.fan_mode` / `fan_points` | `auto` (firmware default), `quiet`, `balanced`, `performance`, or `custom` curve with mandatory thermal safety floors (hands back to firmware at ≥85 °C or sleep) |

<details>
<summary>Full Power HAL tables, EPP/boost rules, USB/PCI/ASPM/S0ix details, Adaptive charging & Fan hwmon drivers</summary>

`android.hardware.power-service.pc` (`power/`) is the device's IPower (AIDL V7), in place of AOSP's
example, which did nothing. It runs as root without capabilities in its own domain, `hal_power_pc`.
Every knob is optional: what a PC does not have is skipped.

**Profiles**, chosen in Settings (`persist.sys.pc.power.profile`, balanced when unset) and applied to
every CPU policy's `energy_performance_preference` (intel_pstate, amd-pstate) and to
`/sys/firmware/acpi/platform_profile`:

| Profile | EPP | Platform profile |
|---|---|---|
| `balanced` | `balance_performance` (or `default`) on AC, `balance_power` on battery | `balanced` |
| `saving` | `power` (or `balance_power`) | `low-power` (or `quiet`, `cool`) |
| `performance` | `performance` | `performance` (or `balanced-performance`) |

On an Intel hybrid CPU the performance cores and the efficient cores get their own EPP (a policy that
covers only one kind; the kinds come from `/sys/devices/cpu_core/cpus` and `cpu_atom/cpus`, or from
`cpuN/cpu_capacity` when there are exactly two values). A CPU that is not hybrid, and a policy over both
kinds, takes the performance cores' value: before #466 it kept `balance_performance` on battery too.
Each pick comes from the policy's `energy_performance_available_preferences`, falling back to the
table's value. Ideas from the CapivaOS phase 1 policy package shared on Reddit.

| Profile | Performance cores | Efficient cores |
|---|---|---|
| `saving` | `power` | `power` |
| `balanced` on battery | `balance_power` | `power` |
| `balanced` on AC | `balance_performance` | `balance_power` |
| `performance` | `performance` | `balance_performance` |

Android's battery saver (`Mode::LOW_POWER`) switches to `saving` and back to the chosen profile, and
only when `saving` changes something.

**A profile for the battery** (opt-in): `persist.sys.pc.power.profile_battery` (`balanced`, `saving`, `performance`)
is the profile while the PC runs on its battery, and `persist.sys.pc.power.profile` the one on AC. Plugging in or
unplugging switches between the two on the `power_supply` uevent, as Googlebook and Windows do per power source.
Unset (the default) keeps one profile for both, as before. Battery saver still wins over both.

Two more knobs follow the profile, both saved before the first write and given back like the others
(`vendor.pc.power.epp_boost_original`, `vendor.pc.power.min_freq_original.policyN`, and when the HAL stops):

| Knob | `saving` | `balanced` | `performance` |
|---|---|---|---|
| `/sys/module/amd_pstate/parameters/epp_boost` (amd-pstate in active mode only; the per-core boost of `kernel/patches/0102`) | `0` | `1` | `0` |
| each policy's `scaling_min_freq` | `cpuinfo_min_freq` (amd-pstate otherwise raises it to its lowest non-linear frequency) | the value found at boot | the value found at boot |

**Boosts and hint sessions** raise the CPU's response for a moment: the EPP of the `performance` profile
on every policy and `epp_boost` `1`, then the profile's own values come back. In `balanced` on battery a
boost takes `balanced` on AC instead (`balance_performance` on the performance cores and on a CPU that is not
hybrid, `balance_power` on the efficient cores), one step above the battery values: touch, animations and
hint sessions kept a Surface Pro 6 boosted 55% of the time on battery, on the `performance` EPP, at about
17 W (#466). Nothing in `saving`. They
come from `Mode::LAUNCH` (1 s), `Boost::INTERACTION` and `Boost::DISPLAY_UPDATE_IMMINENT` (the duration the
framework gives, 1 s without one), and from ADPF hint sessions (`createHintSession`,
`createHintSessionWithConfig`, `getHintSessionPreferredRate`, 2 ms): a reported work duration over the
session's target boosts for 200 ms, and the hints `CPU_LOAD_UP` and `CPU_LOAD_SPIKE` for 500 ms. Sessions place
no threads and set no frequency; the CPU's own governor does that. The platform profile and the fans are not
touched by a boost. To check it:

```
adb shell dumpsys android.hardware.power.IPower/default   # profile, boost requests and starts, epp_boost, sessions
adb logcat -d | grep -E "boost (on|off)|epp boost"            # one line per boost start and end
cat /sys/devices/system/cpu/cpufreq/policy0/energy_performance_preference   # performance while boosted
```

**Googlebook's display and hint options**, each opt-in (`rootdir/init.pc.tuning.rc`, applied at the next start, since
SurfaceFlinger reads them once; property triggers, as the persist properties load before SurfaceFlinger starts):

| Property (`true` turns it on) | Sets | What it does | Risk on our hardware |
|---|---|---|---|
| `persist.sys.pc.display.layer_caching` | `debug.sf.enable_layer_caching` 1 | Layers unchanged for 150 ms are merged once by RenderEngine into one buffer (a cached set), so a still screen costs one layer | Our display HAL runs without overlay planes (`ro.vendor.hwc.use_overlay_planes` 0), so most frames are composed by the GPU anyway: the gain is reading one buffer instead of several. drm_hwcomposer also flattens on its own when idle. Untried on every GPU; a cached set rendered in a wrong color space would show as a flash or a tint (`debug.sf.layer_caching_color_inversion_flickering_fix`) |
| `persist.sys.pc.display.idle_timer` | `debug.sf.set_idle_timer_ms` 1000 | After 1 s without updates the screen drops to the lowest refresh rate of its current mode group | Does nothing on a screen with one rate. On a 120/60 Hz panel each drop and return is a mode change; where modes are not seamless (several i915 and amdgpu eDP panels) that is a black flash, the reason `ro.surface_flinger.set_touch_timer_ms` is 0 (#174). Our HWC has no kernel idle timer (`setIdleTimerEnabled` unsupported) |
| `persist.sys.pc.power.adpf` | `debug.sf.enable_adpf_cpu_hint` true, `debug.hwui.use_hint_manager` true | SurfaceFlinger's main and RenderEngine threads and every app's render thread open hint sessions and report each frame's work; a late frame boosts the CPU (see the boosts above) | Works over binder (no session channel, one call per frame). More boosts on battery: before #466 hint sessions alone kept a Surface Pro 6 boosted 55% of the time. Same on every GPU: it moves the CPU, not the GPU |

`com.android.server.power.optimization.x86_cpu_energy_attribution` (battery usage per app from RAPL and an eBPF program)
stays off: the program is `tp_btf/sched_switch` and our kernel has no BTF (`# CONFIG_DEBUG_INFO_BTF is not set` in
`kernel/pc.config`), RAPL is a module, `/sys/class/powercap` has no SELinux label of its own (system_server may not read
plain `sysfs`), and `energy_uj` is root only. All four are needed before the flag does anything.

**On battery** (no Mains supply online; a PC without a battery is always on AC), checked at start and on
every `power_supply` uevent:

| Knob | On battery |
|---|---|
| `/sys/bus/usb/devices/*/power/control` | `auto`, except HID (mice, touchpads), audio and mass storage (card readers and drives rescan their partitions on resume); Bluetooth adapters never sleep: btusb is loaded with `enable_autosuspend=0` (`kernel/modules.options`), so an adapter stays `on` from the moment it binds, hotplugged ones too (#167, #459: the Barrot dongle `33fa:0001` stopped answering HCI Reset after a suspend until it was replugged). On the Flex10A the dock's keyboard and touchpad (`0603:0002`) stays awake, as a touchpad move did not wake it from its sleep. A USB keyboard with a wakeup switch (a boot keyboard interface, like the Surface Type Cover's) sleeps too, unless it also has a boot mouse interface (a wireless mouse receiver with media keys, #416) or a touchpad or mouse on another HID interface (`INPUT_PROP_POINTER` or `REL_X` on one of its input devices: the ROG Flow Z13's keyboard `0b05:1a30`, whose touchpad did not wake it, so the pointer stayed dead until a key or the screen woke the keyboard, #486), which stays awake; only a Microsoft (`045e`) device on a Surface, the keyboard covers, sleeps despite its touchpad: `power/wakeup` `enabled` (the kernel only suspends an open HID device that may wake the PC, and keyboards wake it anyway), `autosuspend_delay_ms` `3000`, `control` `auto`. That lets the USB controller reach D3, one of the S0ix blockers, and saved about 0.8 W on a Surface Pro 7 (#190). Mice and touchpads alone stay on, so they never wake the PC |
| `/sys/class/scsi_host/host*/link_power_management_policy` | `med_power_with_dipm` |
| `/sys/module/snd_hda_intel/parameters/power_save`, `power_save_controller` | `1`, `Y` |
| `/sys/bus/pci/devices/*/power/control` | `auto`. Left out, so they keep what the kernel or their driver chose: storage controllers (PCI class `0x01xx`: SATA, NVMe, RAID) stay `on`, as the system image is read from the disk behind one; wired network cards (class `0x0200`): r8169 suspends a card that is up without a cable, and on the ASUS X550CC's RTL8411 a cable plugged in later never woke it, so the other end showed a link and Android did not (#389); GPUs (class `0x03xx`): i915, xe, nouveau and amdgpu allow runtime PM themselves where it works; USB controllers (class `0x0c03`): xhci-pci allows it on the controllers known to handle it (xHCI 1.2 and later, Ice Lake, Tiger Lake, some AMD ones) and keeps the rest `on`, such as the AMD Raven and Picasso ones (`1022:15e0`, `15e1`) of the HP 245 G8 that froze on battery (#410). USB host controllers get `power/wakeup` `enabled` only while a device behind them may wake the PC (`UsbWakeup`, #696), and on the Mobile Demand Flex10A (DMI `MobileDemand`, `Flex10A`, #294) `d3cold_allowed` `0`, since D3cold cut the keyboard dock's port power and the dock came back as a new device |
| `/sys/class/drm/card*-eDP-*/amdgpu/panel_power_savings` | `3`, amdgpu's adaptive backlight (ABM) on a built-in LCD panel (amdgpu offers no node for OLED panels or with `amdgpu.abmlevel` set): lower backlight, higher contrast on bright content, as power-profiles-daemon and tuned's powersave profile do on battery. `0` (off) on AC. The kernel applies a new level at the next commit that carries the panel's connector, so after plugging or unplugging AC it shows from the next time the screen turns on (#351) |
| `/sys/devices/system/cpu/intel_pstate/hwp_dynamic_boost` | `0` in the `saving` profile and the `balanced` profile on battery; the value found before the first write in the others (never turned on if it was off). Ideas from the CapivaOS phase 1 policy package shared on Reddit |
| `/sys/devices/system/cpu/cpuidle/intel_c1_demotion` (intel_idle, CPUs that support it) | same as above: `0` while saving, the value found before the first write otherwise |

The value those two held is also kept in `vendor.pc.power.hwp_boost_original` and
`vendor.pc.power.c1_demotion_original`, set just before the HAL's first write. They last until reboot, like the
kernel's state, so a HAL that died while saving (crash, `kill -9`) gives back the real value on its next start
instead of taking the `0` it left as the original. A reboot resets both the kernel and the record. No
`persist` property or file is needed, so the sepolicy only gained the two names and a `get_prop` for the HAL.

The PCIe ASPM policy (`/sys/module/pcie_aspm/parameters/policy`) is not touched: it stays `default` on AC
and on battery, so every link keeps the ASPM states its firmware gave it. An NVMe drive whose firmware put its
link in L1 keeps that saving (#351). Earlier builds wrote `powersupersave`, which turned L0s,
L1 and the L1 substates on for links the firmware had left off; the Samsung AHCI SSD of the MacBook Air 7,2
left the bus (#184), and an HP 245 G8 (Ryzen 3 3300U, AMD AHCI `1022:7901`) froze the moment the charger came
out and hung a few seconds after booting on battery (#410). A PC whose firmware leaves ASPM off on some links
may draw a little more on battery now; a link the firmware already put in L1, as on most NVMe drives, is
unchanged.

On AC and on battery alike, a PCI device no driver is bound to (the Surface Pro 7's IPU4 at `0000:00:05.0` stayed in D0 and blocked S0ix, #190) gets `power/control` `auto` so it goes to D3. Bridges (class `0x06xx`) are left alone. The LPSS (LPIO) functions and the PCIe root ports take the PCI row above on battery while the PC sleeps with s2idle; with S3, bridges, the LPSS functions (class `0x1180`), the SMBus host and the PMC are left out of that row and stay awake, since S3 needs no device in D3. The sensors HAL also writes the accelerometer's `sampling_frequency` (Hz) from the period the listeners asked for: a HID sensor hub otherwise streamed about 120 reports a second, each one an interrupt that kept the package out of its deep states. To check S0ix after a sleep: `/sys/kernel/debug/pmc_core/slp_s0_residency_usec` above 0 and `slp_s0_debug_status` without `No` blockers. The i915 frame buffer compression of that report (the primary plane's pixel format) is a SurfaceFlinger and kernel matter and is not changed here.

**Intel GPU frequency cap**: the profiles cap the GPU's maximum frequency, as a percentage of its factory
maximum (RP0, read only, so a cap left by a HAL that died is never taken for the original) and never below its
minimum: `saving` 75% on battery and 82% on AC, `balanced` 90% on battery, 100% (RP0) otherwise. A GPU that
shows no RP0 falls back to the maximum found at start. The GPU is the DRM card whose PCI vendor is `0x8086`,
not assumed to be `card0`. i915 uses `gt/gtN/rps_max_freq_mhz` and `rps_RP0_freq_mhz` (or `gt_max_freq_mhz`
and `gt_RP0_freq_mhz` beside the card), xe uses `tileN/gtN/freq0/max_freq` and `rp0_freq` of the PCI device.
The HAL puts RP0 back when it stops (SIGTERM) and on the next start. To check it: `logcat -s PowerPcGpuCap`
shows each value written, and `getprop vendor.pc.power.gpu_cap` shows the cap in effect (`card0:i915:75`;
`100` is no cap). Ideas from the CapivaOS phase 1 policy package shared on Reddit.

On AC each knob gets back the value it had before (the kernel's), so a PC that never runs on battery
is never touched. If the HAL restarts while on battery, AC gets `on`, `max_performance`,
`0` and `N` (and `0` for the panel power savings) instead (`vendor.pc.power.battery_tuned` tells it). Devices plugged in on battery get the
battery values too. Wi-Fi power save is left to the framework and wpa_supplicant: nl80211 needs
`CAP_NET_ADMIN`, which a HAL other than Wi-Fi may not have.

**Charge limit** (`persist.sys.pc.power.charge_limit`: a percentage, `0` charges to 100% again, unset
leaves the firmware as it is): `charge_control_end_threshold` on each battery, with
`charge_control_start_threshold` 5 below where it exists (ThinkPad, Dell, Huawei...) and Dell's
`charge_types` switched to `Custom`; machines with only a fixed cap use `charge_types` `Long_Life` or
IdeaPad's `conservation_mode` (about 60%).

**Adaptive charging** (`power/AdaptiveCharging.cpp`, opt-in: `persist.sys.pc.power.adaptive_charging` `true`, off
when unset), as on Pixels and Googlebooks: a PC that is plugged in at about the same time every day and stays plugged
in for hours holds the battery at 80% and finishes to 100% shortly before it is usually unplugged. Only where the
battery would charge to 100% anyway (no charge limit, or `0` or `100`) and the PC has a charge control from the table
above; a fixed cap (IdeaPad, Samsung) holds at its own level.

- Every charging session longer than 15 minutes is logged as its plug and unplug times (UTC epoch seconds) in
  `/data/vendor/pc_power/charge_sessions`, also while the feature is off, so turning it on works from the first
  night it can predict; nothing leaves the PC. The last 60 are kept (`power-pc.rc` makes the directory, `pc_power_data_file`).
  A clock before 2026 (not set yet) and sessions over 3 days (a clock that jumped) are left out.
- When the charger comes in, the sessions of the last 14 days that started within 90 minutes of the same time of day
  predict this one: with at least 4 of them, the expected length is the first quarter of their lengths (so the short
  sessions at that hour pull it down and one long weekend does not stretch every night). Under 5 hours nothing is held.
  Times are UTC, which the 90 minutes cover across a daylight saving change; the vendor HAL needs no time zone.
- The battery should be full 30 minutes before the expected unplug. Charging resumes 6 minutes per percent before
  that (2 hours from 80%, slower than any charger near the top), so it holds at 80% until then and charges to 100%
  after (`charge_control_end_threshold` 80, then 100). Past the expected unplug it stays at 100%.
- A thread checks the plan every 5 minutes; it sleeps with the PC, so a PC asleep on AC at the time to resume charges
  the rest a few minutes after it wakes.
- `vendor.pc.power.adaptive_charging` tells Settings the state: `off`, `learning` (fewer than 4 sessions in two
  weeks), `idle` (nothing to hold now, or on battery), `holding <epoch>` or `finishing <epoch>`, the epoch being when
  the battery should be full. `vendor.pc.power.adaptive_held` `1` while it holds: turning the feature off (also after a
  crash of the HAL) writes the full charge back. `vendor.pc.power.plugged_at` keeps the session's start across a
  restart of the HAL.
- To check it: `dumpsys android.hardware.power.IPower/default` (sessions recorded, plugged in since, expected unplug),
  `cat /sys/class/power_supply/BAT0/charge_control_end_threshold`, `logcat -s android.hardware.power-service.pc`
  (`charging session of N min recorded`, `charge limit 80`).

**Processor and cooling**, in Settings > System > Power when the PC has them:

| Choice | Property | What it writes |
|---|---|---|
| Turbo | `persist.sys.pc.power.turbo` (`1`, `0`; unset leaves the firmware's) | `intel_pstate/no_turbo`, or `cpufreq/boost` (acpi-cpufreq, amd-pstate) |
| Idle states | `persist.sys.pc.power.cstates` (`all`, `light`, `shallow`) | `cpuN/cpuidle/stateM/disable` for states whose exit latency is over 200 us (`light`) or 2 us (`shallow`) |
| Power limits | `persist.sys.pc.power.pl1_ac`, `pl1_battery`, `pl2_ac`, `pl2_battery` (watts; `0` is the firmware's) | ASUS `asus-armoury` `ppt_pl1_spl` and `ppt_pl2_sppt`, else Intel RAPL's package `constraint_0` (long term) and `constraint_1` (short term); the value follows the power source |
| Fan curve (older choice) | `persist.sys.pc.power.fan_curve` (`auto`, `quiet`, `cool`), ignored once `fan_mode` is set (`quiet` maps to `quiet`, `performance` to `cool`, the rest to `auto`) | `asus_custom_fan_curve`'s eight points per fan and `pwmN_enable` (`1` ours, `2` the firmware's), again after every profile change. Before each write the HAL loads the firmware's curve of the current profile (`pwmN_enable` = `3`) and fits ours to the fan: no point below the slowest speed the firmware runs that fan at (30% when the firmware's curve tells nothing), and a stopped fan only where the firmware's curve stops it too. Below that speed the fan stalls and starts again over and over, which is loud (#486: Quiet asked for 0 to 15% around the 49 degrees a ROG Flow Z13 GZ302EA idles at). The firmware's curve of the current profile is also what `auto` runs, so `quiet` never asks more than it at any of its temperatures and `cool` never less (#486: in the saving profile the Z13's own curve is gentler than our Quiet, which blew harder than Automatic); when the result is the firmware's curve at every point, the firmware keeps the fan with its own curve. The HAL logs the firmware's curve it read and the duties it wrote per fan. On a MacBook (`applesmc`, #189) the SMC keeps running the fans and only holds them above `fanN_min`: `cool` raises that floor 30% of the way from the firmware's minimum to `fanN_max` (so the fans already turn at idle), `auto` and `quiet` put the firmware's minimum back. The minimum found before the first write is kept in `vendor.pc.power.fan_min_original`, as with the other saved knobs |

**Fan speed** (`power/FanControl.cpp`, #283). The firmware's own control is the default (`auto`, today's behaviour: nothing is
written and the loop sleeps). Settings picks a mode with `persist.sys.pc.power.fan_mode` (`auto`, `quiet`, `balanced`,
`performance`, `custom`); `custom` takes its curve from `persist.sys.pc.power.fan_points`, `"45:0,60:30,75:100"`
(temperature in degrees Celsius, then duty in percent; 2 to 10 points, temperature strictly rising, duty never falling,
20 to 110 degrees; anything else is `auto`). The presets are curves of the same kind:

| Mode | Points (degrees:percent) |
|---|---|
| quiet | 45:0, 60:25, 70:45, 78:75, 84:100 |
| balanced | 40:15, 55:30, 65:55, 75:80, 82:100 |
| performance | 35:30, 50:50, 60:70, 70:90, 78:100 |

Every 2 seconds the loop reads the hottest of the CPU package sensors (`coretemp` Package id, `k10temp`/`zenpower` Tctl or
Tdie) and the thermal zones (Wi-Fi, battery and NVMe zones left out), reads the curve linearly between points, and writes
`pwmN_enable` = 1 and `pwmN` (0 to 255) of every fan of an allowed driver. The curve is read at a temperature that follows a
rise at once and a fall only after 3 degrees (no hunting around a point). Safety, none of it optional:

- A floor under every curve: 20% from 55 degrees, 40% from 65, 70% from 75. No fan stops on a hot CPU, whatever the curve says.
- From 85 degrees the firmware gets the fans back (`pwmN_enable` = 2) until the temperature is 75 or less.
- Three failed temperature readings in a row (a sensor went away) give the fans back to the firmware.
- The service stopping (SIGTERM from init) gives them back. A crash leaves them in manual only until init restarts the HAL:
  `vendor.pc.power.fan_manual` = 1 tells the new run to give them back first. A driver with no automatic setting gets
  `pwmN_enable` = 0, full speed.
- Resume: the loop writes the enable file again on every tick, so a firmware that reset it is overridden.
- Screen off (`Mode::INTERACTIVE` off, which comes before every sleep): the fans go back to the firmware until the screen
  is on again. The loop cannot follow the temperature while the PC sleeps, and a fan left in manual through s2idle
  could keep the duty it had when the loop stopped.
- A driver that refuses manual control drops the mode to `auto`; a file the driver shows read only is not offered.

| Driver (hwmon name) | What it allows | Here |
|---|---|---|
| `thinkpad` (thinkpad_acpi) | 8 levels through `pwm1`/`pwm1_enable`, with the module's `fan_control=1`, set in `kernel/modules.options` (#489). Without it the files still look writable but refuse every write, so the HAL checks the parameter | levels, full modes |
| `dell_smm` (dell-smm-hwmon) | 3 steps (off, low, high) through `pwmN` | levels, full modes |
| `steamdeck*` (steamdeck-hwmon) | `pwm1` and `pwm1_enable`; the Deck's driver is not in this kernel tree | pwm, full modes once the driver is in |
| `it87`, `it8*`, `nct6*`, `f71*` | full PWM per channel (desktop boards: every channel with a fan and a writable enable file follows the CPU curve) | pwm, full modes |
| `asus` (asus-wmi hwmon) | `pwm1` and `pwm1_enable` where the model has them | pwm, full modes |
| `asus_custom_fan_curve` | the firmware takes eight points per fan; ours are lifted to the fan's slowest running speed and kept under (quiet) or over (performance) the firmware's own curve (#486) | `FanCurve.cpp`: quiet, performance |
| `applesmc` | the SMC runs the fans and holds them above `fanN_min`; `fanN_manual` would switch its protection off | `FanCurve.cpp`: quiet, performance (floor), no manual |
| `amdgpu`, `nouveau`, `nvidia` fans | follow the GPU's temperature, not the CPU's | never touched |

`asus-wmi`'s fan boost mode (`throttle_thermal_policy`) is the platform profile and comes with the power profiles. Where the
HAL has a fan of its own, Settings offers all five modes (`vendor.pc.power.fan_modes`, `vendor.pc.power.fan_kind` is `pwm` or
`levels`); on a laptop with only a firmware curve, `auto,quiet,performance`; otherwise the property is empty and Settings
shows nothing. `vendor.pc.power.fan_status` (`temp=62 percent=40 rpm=3100`) is set while a mode of ours runs.
`dumpsys android.hardware.power.IPower/default` lists the fans found.

Properties the HAL sets for Settings: `vendor.pc.power.turbo`, `.cstates`, `.fan_curve` (`1` when the
control exists), `vendor.pc.power.pl1` and `.pl2` (`min,max` in watts), `.pl1_firmware` and
`.pl2_firmware` (the limits the firmware set, the highest seen before the HAL first writes one; the default writes them back whenever the firmware lets one fall below, such as an EC cutting PL2 to 2 W on battery), `vendor.pc.power.profiles` (the profiles this PC can apply, comma
separated, empty without EPP or platform profile), `vendor.pc.power.charge_limit` (`1` when a limit can
be set) and `vendor.pc.power.charge_limit_fixed` (the fixed cap, when that is all there is). SELinux:
`pc_power_settings_prop` (system_ext public, set by `system_app`) and `vendor_pc_power_prop` (vendor).

</details>

## Kernel tuning

Modular memory and scheduler tuning (inspired by CachyOS, keeping full x86_64 baseline compatibility):

| Component | Default | Effect |
|---|---|---|
| **zram (`zstd`)** | On (50% RAM) | Compressed RAM swap configurable in **Settings > System > Power > Memory** (`auto`/`50`/`25`/`off`/`custom`) |
| **zram via `mmd`** | Opt-in (`persist.sys.pc.zram_manager=mmd`) | Enables zram writeback to `/data` + `lz4`→`zstd` recompression |
| **BORE scheduler** | On | Boosts short-burst interactive/UI tasks over background CPU load (1430 µs → 55 µs p90 latency) |
| **MGLRU + `vm.page-cluster=0`** | On | Keeps executable app pages in RAM under pressure and disables swap read-ahead |
| **`vm.max_map_count`** | `1048576` | Prevents memory-map exhaustion in heavy games |
| **TCP BBR** | Opt-in (`persist.vendor.pc.tcp_bbr=1`) | Built in alongside default `cubic` |
| **`amd-pstate` + Android cgroups** | On | Improved Ryzen EPP caching/per-core boost and working `system_server` cgroup migration |
| **Loop Direct I/O** | On | Avoids double page-cache overhead on `system.img`, `data.img`, add-ons and Ventoy ISOs |

<details>
<summary>Full kernel tuning benchmarks, patch numbers & verification commands</summary>

Changes taken from CachyOS for memory and scheduling, one at a time (#98): each has its own config fragment
in `kernel/config.d/` (merged after `pc.config` and checked like it), its own block in
`rootdir/init.pc.tuning.rc`, and its own kernel patch when it needs one, so it can be measured and
reverted on its own. None of them changes the CPU baseline: the kernel still starts on every x86_64 CPU.

**zram**: compressed swap in RAM, half the RAM's size, compressed with zstd (`kernel/config.d/zram.config`,
`rootdir/fstab.zram.*`). Before, the kernel built zram as a module and nothing set up swap: lmkd killed
cached apps as soon as RAM ran out. Now their memory is compressed first, which matters most on the 4 GB
PCs. zram is built in, so `/dev/block/zram0` exists when init runs `swapon_all` (at `post-fs-data`, after
init has loaded the persist properties). `cat /proc/swaps` shows it. The size is a setting (#326):
`persist.sys.pc.zram` is `auto` (also when unset: half the RAM, as before), `50`, `25`, `off` or `custom`, and
it applies after a restart; the algorithm stays zstd. `custom` takes the size from `persist.sys.pc.zram_percent`
(percent of the RAM; Settings offers 10 to 100, fs_mgr takes up to 200): init writes a one line
`/data/vendor/fstab.zram.custom` at `post-fs-data`, and `/vendor/etc/fstab.zram.custom` links to it
(`rootdir/Android.bp`), so the same `swapon_all` turns it on before zygote. Settings (System > Power > Memory) writes
them, or `setprop persist.sys.pc.zram_percent 75; setprop persist.sys.pc.zram custom`.

**zram by mmd** (opt-in, `persist.sys.pc.zram_manager` `mmd`; `fstab` or unset keeps the fstab above), as on Googlebooks:
AOSP's memory daemon (`system/memory/mmd`, in every build through `base_system.mk`, its aconfig flag on in our release)
sets zram up once the boot completes instead of `swapon_all` at `post-fs-data`, with two things the fstab cannot give:

- writeback: pages that stay idle go to a file on `/data` (`/data/per_boot/zram/zram_swap` on a loop device, 1 GiB, only
  when 1.5 GiB stay free after it; `CONFIG_ZRAM_WRITEBACK`), so they leave RAM without being dropped;
- recompression: idle pages are compressed again with zstd (`CONFIG_ZRAM_MULTI_COMP`), while new pages use the faster lz4.

`init.pc.tuning.rc` points `swapon_all` at `/vendor/etc/mmd.zram.<size>`, which does not exist, so the fstab turns
nothing on (as with `off`), and property triggers set `mmd.zram.enabled`, `.size` (the Memory setting: 50%, 25% or the
custom percentage; `off` keeps zram off), `.comp_algorithm` `lz4`, `.writeback.enabled`, `.recompression.enabled` and
`.recompression.algorithm` `zstd`. Swap then exists from the end of the boot, not from `post-fs-data`. The kernel keeps
the per-page access time mmd's idle marking reads (`CONFIG_ZRAM_TRACK_ENTRY_ACTIME`, `kernel/config.d/zram.config`).
To check it: `cat /proc/swaps`, `cat /sys/block/zram0/backing_dev` (the loop device), `cat /sys/block/zram0/recomp_algorithm`,
`logcat -s mmd mmd_setup`. Not tested on hardware yet: mmd reads the queue depth of the block device under `/data`, which on
an image install is a loop device; if `mmd_setup` logs that it cannot, `mmd.zram.writeback.use_nr_tags_prop` is the way out.

**lmkd** keeps AOSP's defaults, which already match Googlebook's on the points that matter here: it runs on PSI only (this
lmkd has no `ro.lmk.use_psi` switch), `ro.lmk.psi_partial_stall_ms` is 70 (200 only with `ro.config.low_ram`), and
`CONFIG_PSI` is on. Googlebook also sets `ro.lmk.swap_compression_ratio` and `ro.lmk.relaxed_available_memory`, which make
lmkd count compressed anonymous memory as available, so it kills later; they are left out until an A/B on a 4 GB PC shows
fewer kills without stalls (the way the CachyOS changes were measured, #98). `ro.config.ram_based_swap` does not exist in
this tree.

**No swap read-ahead** (`vm.page-cluster 0`, as in CachyOS): zram has no seek time, so reading 8 pages for
every one needed only takes memory. On a Celeron N4100 with 8 GB and 80% of the RAM taken, no app was
killed in 15 relaunches (3 with the default).

**BORE** (Burst-Oriented Response Enhancer, `kernel/patches/0100`, `kernel/config.d/bore.config`): EEVDF
with a burst score per task, so a task that runs in short bursts (an app's UI thread, input) keeps its
place ahead of one that holds the CPU for long stretches (dex2oat, a build in the Linux terminal). On a
Ryzen 5 5600G it took the p90 scheduling latency under load from 1430 µs to 55 µs (#98).
`echo 0 > /proc/sys/kernel/sched_bore` (root) turns it off until the next boot, for an A/B on one kernel.

**MGLRU** (`kernel/patches/0101`, three commits from CachyOS's 7.2/fixes branch, by Baolin Wang): MGLRU
(on in Fedora's config) reclaimed the code pages of running programs after one use, where the classic LRU
keeps them, so under memory pressure an app's code was read back from disk on its next frame. Mapped
executable pages are now promoted after their first use. No option: it changes how MGLRU reclaims.

**Sysctls** (`rootdir/init.pc.tuning.rc`, at `boot`): `kernel.nmi_watchdog` 0, `kernel.sched_schedstats` 0 and
`kernel.sched_autogroup_enabled` 0. On the Ryzen 5 5600G they saved about 0.05 W at idle (inside the noise); they
cost nothing and nothing on the device reads what they turned off.

**Memory maps per process** (`vm.max_map_count` 1048576, at `boot`, as Fedora): the kernel's default of 65530
was too few for Where Winds Meet, which aborted in Scudo with "internal map failure" at 65530 maps (#465,
#479). It is only a limit.

**TCP BBR**, opt-in (`kernel/config.d/bbr.config`): built in, cubic stays the default.
`setprop persist.vendor.pc.tcp_bbr 1` switches to BBR, `0` back to cubic, and the choice is kept across
reboots. It only paces what this PC sends.

**amd-pstate** (`kernel/patches/0102`, five commits from CachyOS's 7.2/amd-pstate branch): fixes to how
the driver caches the EPP value, and a per-core EPP boost, off by default. With `amd_pstate.epp_boost=1` on
the command line (or `1` in `/sys/module/amd_pstate/parameters/epp_boost`), a core that stays at least half
busy gets EPP `performance`, and the policy's EPP comes back 300 ms after it calms down. The policy's EPP
is still the one the Power HAL writes, so the profiles keep working. Active mode, MSR-based Ryzens only. The Power HAL drives it (`1` in `balanced`, `0` in
the other profiles, and during a boost), see Power.

**Android's cgroups** (`kernel/patches/0014`, from Android's common kernel): system_server moves each app's
processes between the cgroup v1 groups of `cgroups.json` (cpuset, cpu and blkio: top-app, foreground,
background) as the app's state changes. Mainline lets a task move another one there only when it is root or
the same user, and every app is a user of its own, so each move failed (`libprocessgroup: AddTidToCgroup
failed to write ...: Permission denied`, about 2000 times a boot on a Celeron N4100): apps stayed in the group
they started in, and the background groups' limits (`blkio.bfq.weight 10` in `init.rc`) did not reach them.
As in Android's kernel, a task with CAP_SYS_NICE (system_server) may now move any task.

**Direct I/O on the loop devices** (#229, `initrd/pc_init.c`): pc-init attaches `system.img`, `data.img`, the
add-ons, the live stick's `userdata.img` and an ISO kept as a file (Ventoy) with `LO_FLAGS_DIRECT_IO`, as apexd does for
the APEXes. The loop device then reads the disk straight into the page cache of the file system inside it; before,
every read went through a second page cache of the image file, with that file's own read-ahead on top. The kernel
keeps direct I/O only when the loop device's block size is at least the alignment the image file needs, so pc-init
sets it to that alignment: `statx(STATX_DIOALIGN)` where the file system reports it (ext4, f2fs), else the logical
block size of the disk under it (512 bytes on most disks, 4096 on 4Kn ones). A file system without direct I/O (ISO
9660: the live ISO's system on a DVD or a stick) keeps 512-byte blocks and the page cache, as before; so does an image
that does not mount on the larger block size (pc-init tries again the old way). The kernel log says which one each
loop device got (`pc-init: loop0: /mnt/src/lineage/system.img, direct I/O on, 512-byte blocks`), and
`/sys/block/loop0/loop/dio` reads `1`.

</details>
