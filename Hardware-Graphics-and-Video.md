Vulkan and OpenGL ES drivers (Mesa, RADV, ANV, hasvk, NVK, ANGLE), hybrid/discrete GPU power management, software graphics fallback, VA-API hardware video codecs, multi-display behavior, CPU requirements and early microcode.

**Contents**

- [Graphics and GPU drivers](#graphics-and-gpu-drivers)
- [Multi-GPU and discrete GPU power](#multi-gpu-and-discrete-gpu-power)
- [Software graphics](#software-graphics)
- [Video decoding and encoding](#video-decoding-and-encoding)
- [Displays](#displays)
- [Processor requirements](#processor-requirements)
- [Early CPU microcode](#early-cpu-microcode)

---

## Graphics and GPU drivers

OpenGL ES (`ro.opengles.version`) and Vulkan features are probed automatically at boot for the active GPU:

| GPU Vendor | OpenGL ES | Vulkan | Notes / Opt-in (**Settings > System > Graphics**) |
|---|---|---|---|
| **Intel** | `crocus` (Gen4–7.5: GLES 2.0–3.2), `iris` (Broadwell+: GLES 3.2) | `anv` (Gen9+), `hasvk` (Broadwell / Cherry Trail) | Gen7 (HD 2500–5000) defaults to OpenGL ES; opt-in *Vulkan on Intel HD 2500 to 5000* (`hasvk_gen7`) |
| **AMD** | `r600` (HD 2000–6000: GLES 3.0–3.1), `radeonsi` (GCN+: GLES 3.2) | `RADV` (GCN+) | Legacy pre-GCN cards supported via Legacy KMS |
| **NVIDIA (`nouveau`)** | `nouveau` (GLES 2.0–3.2 up to Ada), `Zink` (Blackwell) | `NVK` (Turing / RTX 20 & GTX 16+) | Opt-ins: *Reclocking* (Kepler/GT21x), *NVK for older cards* (Kepler–Volta), *OpenGL through Zink* (Turing–Ada) |
| **VMs** | `virgl` (QEMU), `svga` (VMware/VirtualBox) | `Venus` (QEMU when host supports it) | GPUs without Vulkan 1.1 fall back automatically from ANGLE to native Mesa GLES |

<details>
<summary>Full GPU, Vulkan, OpenGL ES, NVIDIA/NVK/Zink, Intel Gen7 & ANGLE details</summary>

- **Vulkan** (`vulkan/`): `vulkan.pc` loads the Mesa driver of the GPU it finds on the render nodes
  (`vulkan_gpu.h`: the GPU on the laptop's panel first, then `vendor.pc.gpu.render_node`, then the last GPU with a
  connected screen, then the last node; Intel by generation, NVIDIA by chipset,
  virtio-gpu only when the host offers Venus, `driver_map.h`; Intel Gen7 and NVIDIA before Turing only with their
  opt-ins below). At boot `pc-drivers.sh` runs `pc-vulkan-probe`, which
  makes the same lookup without loading a Vulkan driver, and keeps the Vulkan features when it finds a GPU. With
  none, `pc-no-vulkan.xml` is laid over them and apps draw with OpenGL ES. The version feature says 1.3: Mesa is built
  without `android-strict` (`BoardConfig.mk`), so RADV, anv and NVK report 1.4 and hasvk 1.2 or 1.3, as on Linux. The probe used to
  create a Vulkan instance, which hung at that point of the boot on anv, NVK and Venus (the driver waited for the
  allocator service), so its timeout took the features away on those GPUs (#378); a timeout now keeps them. Check:
  `dmesg | grep pc-vulkan-probe` shows `exit 0: /dev/dri/renderD128 i915 vulkan.intel.so`, and
  `pm list features | grep vulkan` lists `android.hardware.vulkan.version` and `android.hardware.vulkan.level`.
  Apps made for Vulkan 1.0 (Payback 3) crashed setting up their swapchain: Android's loader asked about the R8G8B8
  format through a function a 1.0 instance does not have (frameworks/native, #378).
- **OpenGL ES version** (`gles/`, #454): `ro.opengles.version`, which apps get as `reqGlEsVersion` and Play uses to
  pick what a PC can install, is the version the GPU's Mesa driver runs. It was 3.2 for every PC, and on an Intel HD
  4000 (crocus) My Talking Tom 2 was offered and asks EGL only for 3.2 and then 3.1 (bgfx); with the driver at 3.0
  both `eglCreateContext` calls failed and the game stayed on its splash screen. crocus now samples stencil on Ivy
  Bridge through its gen7 R8 shadow, the one feature Ivy Bridge lacked for 3.1 (external/mesa3d, #454). In post-fs, after `pc-gpu-power.sh` has chosen the GPU, `pc-opengles.sh` runs `pc-gles-probe`: it
  loads Mesa's EGL on `EGL_PLATFORM_DEVICE_EXT` (no window, no gralloc), takes the GPU Mesa gives apps
  (`vendor.pc.gpu.render_node`, else the first GPU of `drm.gpu.vendor_name`, else the first that loads, else
  llvmpipe), makes an OpenGL ES 2 context and reads `GL_VERSION`, which Mesa sets to the highest version the driver
  can do. `init.pc.rc` copies the answer to `ro.opengles.version`, or 3.2 when there is none (10 s timeout; a GPU
  whose OpenGL runs on Zink, NVIDIA Blackwell, can wait there for the allocator service). No build.prop sets it any
  more: the property is set once. From the source: Intel GMA X4500 and Ironlake 2.0, Sandy Bridge 3.0, Ivy
  Bridge 3.1, Haswell and iris (Broadwell on) 3.2; radeonsi 3.2; r600 3.0 on HD 2000-4000 and 3.1 on Evergreen and Cayman;
  Radeon X300-X1950 (r300, not built) llvmpipe; nouveau 2.0 on GeForce 6/7, 3.0 on G80-GT200, 3.1 on GT21x and
  Fermi, 3.2 from Kepler on; llvmpipe 3.2; virgl, svga and Zink depend on the host or the Vulkan driver. Check:
  `dmesg | grep pc-opengles` shows `exit 0: 196608 /dev/dri/renderD128 OpenGL ES 3.0 Mesa ...`, and `getprop
  ro.opengles.version` gives the same number (196608 is 3.0, 196609 3.1, 196610 3.2, 131072 2.0).
- **NVIDIA** (nouveau, #257): Vulkan runs on NVK from Turing (RTX 20, GTX 16) on. `vulkan_pc.c` asks the render node
  for nouveau's chipset (`NOUVEAU_GETPARAM_CHIPSET_ID`, 0x160 and up); older GeForce cards (Tesla to Volta) keep
  nouveau's OpenGL and no Vulkan, so `pc-drivers.sh` takes the Vulkan features away there as before. Turing and
  newer run NVIDIA's GSP firmware (`nvidia/<chip>/gsp/gsp-570.144.bin`, 535.113.01 as the fallback), which nouveau
  loads by itself; most of those chips reach it through a symlink to another chip's folder (`ga106/gsp ->
  ../ga102/gsp`), and `kernel/stage_firmware.sh` now puts linux-firmware's symlinks in the image as symlinks
  (`pc_firmware_links`). Copied as files, a link to a folder had come out as an empty file, and each link to a file
  was a second copy of it (437 MB). OpenGL stays on nouveau's own driver up to Ada
  (`vendor.mesa.nouveau.use.zink=false` in `device.mk`; Mesa's loader would pick Zink on NVK there), unless the
  person turns Zink on (*OpenGL through Zink* under "NVIDIA options, off by default" below). Blackwell, which
  nouveau's OpenGL does not run, gets Zink. In a gbm device (minigbm's `gbm_mesa`, the gralloc allocator and every
  process's mapper) Zink never started before #682: Mesa's gbm asked for a kopper screen, and kopper is not built
  for Android (`kopper_stubs.c` returns no screen). gbm fell back to `kms_swrast`, which cannot make buffers on a
  render node, every allocation failed and SurfaceFlinger aborted on "output buffer not gpu writeable" every five
  seconds. Our Mesa (`external/mesa3d`, `src/gbm/backends/dri/gbm_dri.c`) gives Zink a DRI3 screen on Android, as
  EGL's Android platform does. With Zink running there, the allocator process itself then aborted on "gralloc-mapper
  is missing": NVK asks Mesa's `u_gralloc` for a gralloc while it enumerates its GPUs, the IMapper 5 backend builds
  libui's `GraphicBufferMapper`, and libui, looking up the allocator from inside the allocator, gets the process's
  own binder with another class ("Class descriptor collision?") and finds no mapper. The allocator service
  (`external/minigbm`, `cros_gralloc/aidl/Main.cpp`) sets `MESA_GRALLOC_NO_IMAPPER=1` at startup and our Mesa
  (`src/util/u_gralloc/u_gralloc.c`) then leaves the IMapper backend out in that process only; it allocates and never
  imports a buffer, so nothing is lost. `pc-gles-probe` (EGL's device platform at post-fs) still asks for kopper with Zink and
  reports llvmpipe there; its OpenGL ES version is 3.2 either way. Check: `logcat -d | grep GBM-MESA` shows no
  `Unable to create BO`, `logcat -d | grep "gralloc-mapper is missing"` shows nothing, and `dumpsys SurfaceFlinger` names `zink` with `NVK` as the renderer. To try Zink on Turing to Ada until the next boot: `setprop
  debug.mesa.nouveau.use.zink true` (Mesa reads `debug.mesa.*` before `vendor.mesa.*`), then `stop; start`. Check: `dmesg | grep -i gsp` shows `RM version: 570.144`, and
  `cmd gpu vkjson` names the card with `NVK` in its `deviceName`. Before Volta the display reads the pitch of a
  linear buffer in units of 256 bytes, and Mesa gave linear scanout buffers the 128 byte alignment of any texture
  (it looked for the bind flags in the wrong field): on a screen whose width is not a multiple of 64 pixels (1680,
  1440, 1366) the display stopped and the screen froze (#340). Our Mesa (`external/mesa3d`) gives them 256 bytes,
  and `kernel/patches/0052` refuses a plane whose linear pitch the display cannot read, so drm_hwcomposer composes
  that layer on the GPU instead. From Volta on, nouveau programmed a plane that did not fit within the screen's mode
  with its full size: the first frame after a switch to a smaller mode, still composed at the old size, stopped the
  display (`core notifier timeout`, `wndw-0: timeout`, every later commit `EBUSY`, no signal on the monitor, #533).
  `kernel/patches/0097` refuses such a plane in the atomic check, so the commit fails instead. GT21x, MCP89 and Fermi
  logged `drm: failed to create ce channel, -22` on every boot, since nouveau asked their FIFO for a privileged copy
  channel only Kepler and later have (#588); `kernel/patches/0098`, pending upstream, asks for it only there.
  With GSP firmware, a DP AUX transfer or link training whose RPC got no answer read the reply through the NULL pointer
  the failed RPC leaves: when GSP-RM did not come back from S3, the hotplug work's EDID read oopsed in
  `r535_dp_aux_xfer` and the PC hung on the panic (#560). `kernel/patches/0116` returns the error instead. On
  Ampere and later, nouveau gave a falcon 20 ms to scrub its memories after a reset; coming out of S3 that is not
  always enough, the booter was loaded anyway and GSP-RM failed to resume (`gsp: init failed,
  -110`). `kernel/patches/0117` waits up to 4 s like NVIDIA's driver, and on a timeout prints `memory scrubbing not
  done, HWCFG2 ...`.
  Mesa did not offer `EGL_ANDROID_native_fence_sync` on nouveau, which Chrome and WebView create without checking:
  every `eglCreateSync` failed with `0x3004`, the GPU process restarted in a loop and quit, and pages flickered
  (#588, GT218). Our Mesa now exports a nouveau fence as a sync file (`DMA_BUF_IOCTL_EXPORT_SYNC_FILE` on the
  fence's own buffer, which the submission writes) and waits on imported ones on the CPU, on nv50 and nvc0.
  Check: `dumpsys SurfaceFlinger | grep 'Sync configuration'` names `EGL_ANDROID_native_fence_sync`.
  Mesa offered EGL configs on nouveau only in BGRA order: every window logged `Native format mismatch: 0x1 != 0x5`
  and apps that ask for an RGBX config (GLSurfaceView's default) closed with `No config chosen` (#703, GF108). Our
  Mesa (`nv50_formats.c`, nv50 and nvc0) marks RGBA8888 and RGBX8888 as display formats, which the display engine
  scans out on every nv50+ GPU, so those configs exist. Texture clears (`glClearTexImage`, used by Skia and Chrome) read a plain surface
  template as nouveau's own surface and set up the render target from stack garbage: the GPU trapped
  (`RT_WIDTH_OVERRUN`, PTE write faults, `DATA_ERROR` on method `0x19d0`), the channel was killed and the app or
  SurfaceFlinger restarted, back to the login screen (#340). Our Mesa carries Mesa's own fixes for it, backported.
  A killed channel no longer crashes Mesa in `pushbuf_dump` (the rejected pushbuf
  zeroed the memory limits); a robust context gets a reset status, any other ends with
  `nouveau: the kernel killed the GPU channel` in logcat, and `nvc0: linear render target ...` names a linear
  render target the 3D engine cannot use. A GK104/GK106/GK107 that hangs with `SCHED_ERROR 0a [CTXSW_TIMEOUT]` and
  nothing else now logs, before the channel is killed, `ctxsw timeout:` lines with the engine status, PGRAPH's last
  method and the class on its subchannel, the FECS/GPCCS context switch state and each PBDMA's method and push
  buffer pointers (`kernel/patches/0056`, diagnostic only, one dump every 10 s at most; `dmesg | grep 'ctxsw
  timeout'`). Such a timeout usually fires in the middle of a context switch, and the recovery reset the engine
  only if it was still on the channel being killed: once the switch had moved it to the next channel the hung
  engine was left as it was, the hang came back every few seconds on other apps until SurfaceFlinger lost its
  channel, and the session restarted (#340). `kernel/patches/0061` resets an engine that timed out whatever
  channel it is on by then, and says so in dmesg (`reset after timeout done`, or `failed` with the error).
  On a GTX 660 the first timeout still comes after about 4 s with the GPU stopped while it switches away from
  SurfaceFlinger's channel, with PGRAPH in a context switch and the outgoing channel not yet saved: the step of
  nouveau's own context switch firmware that never ends is not in that dump. `kernel/patches/0082` adds it:
  `ctxsw timeout: fecs0 trace ... [ ... ]` (and one line per GPC) decodes the firmware's own trace word (`auto`,
  `save`, `load`, `chan`, `mmctx`, `strwait`, `wait`...) with the done bit it waits on, and `ctxsw timeout: fecs
  fuc` the registers each step polls (diagnostic only, same rate limit).
  That trace shows FECS in the idle wait ctx_xfer starts with: it asked PGRAPH to go idle and some unit never
  drains. `kernel/patches/0096` names it: `ctxsw timeout: gr busy [ ... ]` decodes PGRAPH's status bits with the
  busy GPC and ROP masks, `fecs engine status` the FECS engine status and RED_SWITCH pause/power bits, `gr units
  not empty [ ... ]` every hub unit that is not empty with its state (`rastwod=stalled`, `gpc1=quiescent`...),
  and one set of lines per GPC (GPCCS status, idle state, RED_SWITCH, activity fields, each TPC) and per ROP
  (activity, RED_SWITCH, CROP/ZROP status). Diagnostic only, same rate limit.
  nouveau maps a buffer in video memory for the CPU through a copy with rows as wide as the picture
  (6720 bytes for 1680 pixels) while the buffer's rows are 6912 bytes, and the software video encoder read the
  screen recording with the buffer's stride: diagonal streaks (#340). minigbm now hands a lock rows laid out with
  the buffer's pitch whenever Mesa's map has another (`minigbm: The map has a pitch of ... its rows are copied` in
  logcat, once per buffer), and the pixel stride gralloc gives out is that pitch too.
- On i915, gralloc maps a linear buffer on its own pages (write-back through the LLC, write-combined when uncached)
  instead of through Mesa's staging copy, which reached the buffer only after the unlock: the hardware encoder read
  unwritten frames and video calls showed green flashes (#558). Other drivers keep Mesa's map.
- **NVIDIA options, off by default** (Settings > System > Graphics, or the properties by hand):
  - *Reclocking* (`persist.sys.pc.gpu.reclock true`): nouveau leaves a card at the clocks its firmware started it
    with, often a third of its speed. `rootdir/pc-gpu-clock.sh` (from `init.pc.rc` once the boot completed, and at
    each change) writes `auto` to `/sys/kernel/debug/dri/<PCI address>/pstate`, the card's fastest level on AC and
    battery; nouveau's fan control follows the temperature. Only Kepler (GTX 600/700, GK104 to GK208) and the
    GeForce GT 2xx/3xx (GT21x) take it: Maxwell, Pascal and Volta need NVIDIA's signed power firmware, which nouveau
    does not have, and from Turing on the GSP firmware sets the clocks. Turned off, a card the script raised goes back
    to its slowest level (a card it never touched stays as it is). Some Kepler boards are unstable at their top memory
    clock: the option is for the person to try. Check: `logcat -s pc-gpu-clock` and
    `cat /sys/kernel/debug/dri/0000:*/pstate` (the `AC` line). The same at boot without Settings:
    `nouveau.config=NvClkMode=auto` on the kernel command line.
  - *NVK for older cards* (`persist.sys.pc.gpu.nvk_older true`, or `pc.nvk=older` on the kernel command line): Mesa's
    NVK is conformant from Kepler on, and runs Kepler to Volta without GSP firmware, at the clocks nouveau sets
    (Maxwell, Pascal and Volta at their boot clocks). With the option on, `pc-drivers.sh` sets
    `vendor.pc.gpu.nvk_older` before `pc-vulkan-probe` runs, and the probe and the Vulkan HAL (`vulkan/vulkan_gpu.h`,
    `nouveau_vulkan_driver_for_older` in `driver_map.h`, chipset 0xe0 and up) give those cards `vulkan.nouveau.so`, so
    the Vulkan features stay and apps and browsers may draw with Vulkan and ANGLE. `rootdir/pc-gpu.rc` keeps the choice
    as `/metadata/pc-nvk-older` (read in post-fs, before `/data` may be decrypted): it takes effect at the next start.
    OpenGL stays on nouveau's driver. Fermi and Tesla have no Vulkan driver either way. Check: `dmesg | grep
    pc-vulkan-probe` gives exit 0 with `vulkan.nouveau.so`, and `cmd gpu vkjson` names the card with `NVK`.
  - *OpenGL through Zink* (`persist.sys.pc.gpu.zink true`): OpenGL and OpenGL ES through Mesa's Zink on NVK instead of
    nouveau's own OpenGL, on Turing to Ada (RTX 20 to 40, GTX 16), the way Mesa's loader picks it upstream.
    `rootdir/pc-gpu.rc` keeps the choice as `/metadata/pc-zink`; at the next start `pc-drivers.sh` (post-fs) sets
    `vendor.mesa.nouveau.use.zink true` when that file is there and `pc-vulkan-probe` found NVK
    (`vulkan.nouveau.so`) on the GPU apps draw with. Mesa reads the option from `debug.mesa.*`, then `vendor.mesa.*`
    (`external/mesa3d` `src/util/os_misc.c`), and the property is readable by every process (`vendor_mesa_prop`).
    Post-fs, not a property trigger or a persistent property: Mesa's choice has to be made before `pc-gles-probe`
    (post-fs), the gralloc allocator, SurfaceFlinger and the apps load it, so that all of them use the same driver,
    and persistent properties are only loaded in post-fs-data. Without NVK on that GPU (Fermi, Tesla, Kepler to Volta
    without *NVK for older cards*, firmware that did not load) the choice does nothing: forced there, Mesa would load
    Zink, find no Vulkan device, and nothing could draw. With *NVK for older cards* on, Kepler to Volta take Zink
    too. Blackwell has Zink either way. Check: `getprop vendor.mesa.nouveau.use.zink` gives `true`, and `dumpsys
    SurfaceFlinger | grep GLES` names `zink`.
- **Intel Gen7 Vulkan, off by default** (#664, Settings > System > Graphics, or the property by hand): Ivy Bridge,
  Haswell and Bay Trail (Intel HD 2500 to 5000, Iris 5100 and Iris Pro 5200) run Vulkan on Mesa's hasvk, whose memory
  heap is 3/4 of the GPU address space (`anv_compute_sys_heap_size` in `src/intel/vulkan_hasvk/anv_device.c`). i915
  gives Gen7 a 2 GiB space (31-bit aliasing PPGTT), so the heap is about 1.5 GiB whatever the RAM, and Unity games
  ran out of it (Oxide Survival Island on an HD 4600: `Vulkan - Out of memory!`, then a SIGSEGV in libunity). Without
  Vulkan the same games draw with OpenGL ES on crocus. So those GPUs have no Vulkan unless the person turns on
  *Vulkan on Intel HD 2500 to 5000* (`persist.sys.pc.gpu.hasvk_gen7 true`, or `pc.hasvk=gen7` on the kernel command
  line): `rootdir/pc-gpu.rc` keeps the choice as `/metadata/pc-hasvk-gen7`, `pc-drivers.sh` sets
  `vendor.pc.gpu.hasvk_gen7` before `pc-vulkan-probe` runs, and the probe and the Vulkan HAL give those GPUs
  `vulkan.intel_hasvk.so` (`intel_vulkan_driver_for_gen7` in `driver_map.h`), from the next start on. Off, the
  Vulkan features are taken away at boot as on a Sandy Bridge: apps, Chromium and WebView draw with OpenGL ES, ANGLE
  is not given to apps that ask for it (*ANGLE without Vulkan* below), and SurfaceFlinger's RenderEngine stays on
  OpenGL ES (it only takes Vulkan when a Vulkan device can be created). Broadwell (48-bit address space, the heap is
  the RAM) and Cherry Trail/Braswell (4 GiB, a 2 GiB heap) keep hasvk. Both opt-ins are the `VULKAN_OPT_INS` table in
  `vulkan/vulkan_gpu.h`; `pc-vulkan-probe opt-in` prints the one the GPU depends on, on or off, and `pc-drivers.sh`
  keeps it in `vendor.pc.gpu.vulkan_opt_in` (`hasvk_gen7`, `nvk_older`) for Settings. Check: `getprop
  vendor.pc.gpu.vulkan_opt_in` gives `hasvk_gen7`; off, `dmesg | grep pc-vulkan-probe` gives `exit 1: no GPU with a
  Vulkan driver`; on, `exit 0: /dev/dri/renderD128 i915 vulkan.intel_hasvk.so`.
- **ANGLE without Vulkan** (#229): ANGLE, Android's OpenGL ES on Vulkan, needs a GPU with Vulkan 1.1. On a GPU
  without a Vulkan driver (GeForce before Turing, Intel HD 3000 and older, Intel Gen7 without its opt-in) an app that asks for ANGLE (the
  `com.android.graphics.driver.prefer_angle` manifest opt-in, honoured since `ro.vendor.api_level` is 202604, the
  per-app ANGLE setting in Developer options, or `persist.graphics.egl=angle`) got `EGL_NOT_INITIALIZED` and closed
  (Strike Ops on a GeForce GTS 450). `GraphicsEnvironment` in frameworks/base now gives such an app the native Mesa
  driver when the device does not declare `android.hardware.vulkan.version` 1.1, which `pc-drivers.sh` takes away
  at boot when `pc-vulkan-probe` finds no Vulkan GPU. Where Vulkan runs, ANGLE is chosen as before. Check: logcat
  shows `GraphicsEnvironment: No Vulkan 1.1 driver for ANGLE, <package> uses the native GLES driver`, and no
  `Unload system gl driver` for that app.

</details>

## Multi-GPU and discrete GPU power

- On dual-GPU systems, one render node (the GPU driving the built-in panel, or the connected monitor on desktops) renders everything (`vendor.pc.gpu.render_node`) while monitors wired to a secondary GPU display copied frames via `drm_hwcomposer`.
- Idle AMD discrete GPUs with no connected output automatically runtime-suspend (`D3cold`).
- **MacBooks with `gmux`:** switching to the Intel iGPU is opt-in via the GRUB entry **MacBook: Intel GPU, experimental** (`apple_gmux.igd=1`).

<details>
<summary>Technical details (<code>pc-gpu-power.sh</code>, MacBook gmux & cross-GPU scanout)</summary>

- **One GPU draws everything** (#398, `rootdir/pc-gpu-power.sh`): the script also publishes the render node of the GPU that
  drives the panel as `vendor.pc.gpu.render_node` (for example `/dev/dri/renderD129`). Mesa's Vulkan loader (RADV, ANV,
  hasvk, NVK), its EGL and the codec2 service use that node only, so a laptop with an AMD iGPU and an AMD dGPU no longer
  draws Chrome and Unity into buffers minigbm allocated on the other GPU (scrambled tiles). Without a panel (a desktop
  with two render nodes) it publishes the last render node whose GPU has a connected screen (#290). One GPU: nothing
  changes.
- **Discrete GPU off when idle** (#189, `rootdir/pc-gpu-power.sh`, post-fs, before the composer opens the cards):
  - *MacBook with gmux* (apple-gmux, built in: `kernel/config.d/gmux.config`): the firmware leaves the panel mux on the
    discrete Radeon when the system is not macOS, so i915 cannot read the eDP link ("failed to retrieve link
    info, disabling eDP") and the Radeon drives the screen at 50 to 60 C at idle (no ACPI power resource: only gmux
    can cut the power). Kernel patch `0024` can switch the mux and the default VGA device to the Intel GPU in
    gmux's probe, but it is **off by default on every model**: version 20261207-1737 did it on the MacBookPro11,5
    and the screen went black with the system never coming up (#189). The switch happens only with
    `apple_gmux.igd=1` on the kernel command line (GRUB entry "LineageOS (MacBook: Intel GPU, experimental)").
    Then the script waits for both GPUs and the internal panel on the Intel one, and writes `OFF` to
    vga_switcheroo; no panel on the Intel GPU: it writes `DIS` and the Radeon takes the panel back. Without the
    parameter the Radeon stays the active GPU and the script changes nothing here. `vendor.pc.dgpu` says `off` or
    `back` when the switch ran; `pc.dgpu=on` on the kernel command line leaves everything as the firmware has it.
    **With the Radeon off, the ports wired to it (HDMI, Thunderbolt/DisplayPort) show nothing**: write
    `echo ON > /sys/kernel/debug/vgaswitcheroo/switch`, then `echo DIS > ...`, as root in the Terminal, for an
    external screen. Check with `apple_gmux.igd=1`: `cat /sys/kernel/debug/vgaswitcheroo/switch` shows
    `IGD:+:Pwr` and `DIS: :Off`; `dmesg | grep -i gmux` has "switching the panel to the integrated GPU".
    The switched-off GPU's HDMI audio controller used to make `pc-audio.sh` hang (#277): unbinding it never ended
    (the kernel kept its card locked, patch `0039`), so the speakers had no sound and the PC could not power off.
    The kernel now unbinds it, and `pc-audio.sh` leaves a powered-off controller unbound, so the built-in sound card
    is card 0 (`cat /proc/asound/cards`).
  - *Any other AMD discrete GPU* that drives no screen and is not the boot GPU gets `power/control` `auto` (GPU,
    its audio function and the bridge above), so amdgpu or radeon runtime-suspends it while nothing uses it
    (D3cold where the board has `_PR3`). `/sys/bus/pci/devices/<addr>/power/runtime_status` shows `suspended`.
    A GPU that drives a connected output is left alone. NVIDIA keeps its own handling in `pc-drivers.sh`.
  - *Which GPU draws*: gralloc (minigbm's gbm_mesa driver) allocates every buffer on the render node of the GPU that
    drives the laptop's own panel (eDP, LVDS or DSI connected), and the Vulkan dispatcher (`vulkan_pc.c`) follows the
    same rule; with no such panel it is the node `pc-gpu-power.sh` published at boot (`vendor.pc.gpu.render_node`,
    fixed for the whole boot, so a monitor plugged in later moves nothing), else the last GPU with a connected screen,
    else the last render node. A hybrid laptop with Intel on the panel and an AMD card beside it used to draw on the
    AMD GPU into buffers the Intel display engine could not read (white screen with horizontal bands, #192). A desktop
    with its monitor on the Intel iGPU and an RTX card on nouveau, which registers its render node last since it loads
    GSP, drew on NVIDIA and showed nothing (#290). `logcat | grep minigbm` shows `Found GPU ... (<reason> node ...)`,
    the reason being `panel`, `published`, `screen`, `only` or `last`.
  - *A monitor on the other GPU* (the HDMI port of an NVIDIA card on nouveau, the panel on Intel): the panel's GPU
    draws everything and `drm_hwcomposer` shows that display through a copy of each frame. Its client target is
    allocated linear (minigbm, only while connected screens hang on two GPUs), the display's GPU copies it into a
    scanout buffer of its own (EGL on its render node, `libEGL_mesa.so`; the CPU if EGL fails) on a separate thread,
    and the plane flips to the copy. The copy runs about one frame behind; the client target before is released with
    the fences of its dma-buf (taken once its copy is submitted, `DMA_BUF_IOCTL_EXPORT_SYNC_FILE`), which the renderer
    waits for before drawing into it again: no frame is drawn over while it is copied, and the panel is never held
    back. A client target already imported on the display's GPU is kept (five at most, released on a mode or size
    change) instead of imported again for every frame (the lag and flicker on a 240 Hz monitor). The monitor keeps its own refresh rate. Laptops with one GPU, and PCs with no panel, are unchanged.
    `logcat -s drmhwc` shows `Display N is on another GPU than the renderer`, `Client target copy path ...: EGL` and,
    every two seconds, the copy rate and time (about 3.4 ms when idle at 1080p; a mean far above that while the screen moves is what to report).
  - If the Radeon stays on as the display GPU, idle heat comes from its clocks: amdgpu's SI power management
    (`cat /sys/class/drm/card*/device/pp_dpm_sclk pp_dpm_mclk power_dpm_force_performance_level`) most likely keeps the memory
    clock high on a panel as large as 2880x1800 (switching it needs enough blanking time; not measured here, the
    readings are for the reporter), a kernel matter, and switching the panel to the Intel GPU is the fix.

</details>

## Software graphics

PCs or VMs without 3D hardware acceleration (`nomodeset` / safe graphics, Hyper-V, VirtualBox without 3D, QEMU/Proxmox without virgl) automatically fall back to multi-threaded **Mesa `llvmpipe`**.

<details>
<summary>Technical details (<code>kms_swrast</code>, <code>dri_sw</code> & <code>ClientTargetConverter</code>)</summary>

A PC or VM without a 3D GPU draws with Mesa's llvmpipe: safe graphics (`nomodeset`, simpledrm on the
firmware's framebuffer), Hyper-V (`hyperv_drm`), VirtualBox without 3D, and QEMU or Proxmox without virgl
(standard VGA on `bochs-drm`, virtio-gpu without 3D). Nothing chooses this mode; each part falls back on its
own. llvmpipe compiles shaders to native code with LLVM and draws on every CPU core; softpipe, one thread
without a compiler, stays as the fallback (`setprop debug.mesa.gallium.driver softpipe`, then restart the
framework). The renderer string says which one runs (`dumpsys SurfaceFlinger | grep GLES`: "llvmpipe (LLVM
16.0.0, 256 bits)", 128 bits on a CPU without AVX). Builds before #358's llvmpipe ran softpipe.

- minigbm allocates dumb buffers on the KMS card when there is no render node, or when the render node cannot
  render (vmwgfx with 3D off, virtio-gpu without virgl). Mesa's gbm makes them with llvmpipe on the card
  (`kms_swrast`), which exports them as dma-bufs (softpipe does since 9b1566f89 in our external/mesa3d). Before
  that, every buffer came without an fd and SurfaceFlinger aborted in a loop with "output buffer not gpu
  writeable" (#358).
- Mesa's EGL finds no render node it can use and draws with llvmpipe in every process. llvmpipe imports the
  buffers as dma-bufs and draws in them in place (external/mesa3d, `dri_sw` winsys). A virtio-gpu without 3D
  takes the same path, and EGL drops DRM master on any card it opens, so the composer keeps the screen
  (external/mesa3d 0b2eae2ba; SurfaceFlinger held master and the composer fell back to a headless
  display).
- drm_hwcomposer shows the RGBA client target as it is where the screen takes it (simpledrm with kernel patch
  0027, virtio-gpu with virgl). A screen that lists only XRGB8888 (`hyperv_drm`, `vboxvideo`), or that refuses
  the client target (vmwgfx without 3D), gets a CPU copy of each frame with red and blue swapped
  (`hwc/ClientTargetConverter.cpp`, logcat tag `drmhwc`: "the CPU converts the client target").

</details>

## Video decoding and encoding

- **Hardware VA-API Codec2:** decodes H.264, HEVC (incl. Main 10 / P010), VP8, VP9 and AV1 (8-bit) and encodes H.264 on AMD and Intel (`iHD` / `i965`).
- **Troubleshooting:** disable hardware video with `setprop persist.vendor.pc.hwvideo 0` (forces software codecs). Intel `xe` GPUs (Lunar Lake+) use software decoding by default; test hardware decoding with `setprop persist.vendor.pc.hwvideo.xe 1` + reboot.

<details>
<summary>Technical details (Codec2 HAL, Intel tiled VPP copy, AV1/HEVC/H.264 fixes)</summary>

- **Video**: Codec2 through the AIDL HAL (`media.c2.hal.selection=aidl`) and a seccomp addition for Mesa in
  `media.swcodec`. The video engine of the GPU decodes H.264, HEVC, VP8, VP9 and AV1 and encodes H.264
  (`codec2/`, VA-API); apps get it first, except AV1
  (its 10-bit streams are not decoded), and the software codecs stay. A new frame rate or bitrate goes to the
  running H.264 encoder: WebRTC moves the frame rate a few times a second in a video call, and an encoder opened
  again for each move sent a key frame with new headers and a rate control started over each time (#558).
  The service is the vendor's Codec2 store,
  `android.hardware.media.c2.IComponentStore/default`, the name the framework and native Codec2 clients ask for
  (#525); the software codecs keep `IComponentStore/software`. HEVC Main 10 is decoded too, when the driver has
  `VAProfileHEVCMain10` (`vainfo`): the frames are P010 (`HAL_PIXEL_FORMAT_YCBCR_P010`), a 10-bit stream is told to the
  framework as the output format `color-format` P010, and a driver without Main 10 does not declare the profile. VP9
  profile 2 is not decoded. Every H.264 Baseline stream is decoded as Constrained Baseline, whatever its constraint
  flags say (system/desktop/cros-codecs): the clips WhatsApp sends, `avc1.42001F`, set none and closed the decoder (#565).
  After a seek or a loop the decoders start again at the next key frame (H.264 IDR,
  HEVC IDR, CRA or BLA, VP8, VP9 and AV1 key frames): the HEVC pictures that lean on the frames before a CRA
  (RASL) are dropped, not decoded against missing references (#357).
  AV1 global motion that jumps far from the previous frame's (a fast pan) is read in full: the parser left out the
  start of the range of the last subexponential code (system/desktop/cros-codecs), and the warped blocks broke and
  spread until the next key frame on every GPU, as YouTube's 1080p AV1 did (#472, #550).
  `logcat -s PcDecoder PcOutputBlocks minigbm` shows `10-bit stream: frames are P010`.
  First tested on a Ryzen 5600G; the Intel paths here come from reports on Intel PCs (#125, #547). `setprop
  persist.vendor.pc.hwvideo 0` turns the video engine off (only the software codecs stay), at once and after restarts. On Intel GPUs on the `xe` kernel driver (Lunar Lake and later) the decoders are not offered, so video uses the software decoders: the decoded frames came out as green static (#160). `setprop persist.vendor.pc.hwvideo.xe 1` and a restart lets the decoders use that GPU again, for testing. Output buffers and copies: a SurfaceView's buffers (the screen's, `HW_COMPOSER` in the buffer queue's usage) get the decoder's frames with no copy, in the driver's layout (tiled on Intel, with its modifier). Every other buffer (an app's SurfaceTexture or ImageReader, as Facebook, Instagram and Chromium play through, and ByteBuffers) is linear. Intel's media drivers (iHD, i965) write decoded frames tiled whatever the buffer says (#62), so on Intel such a buffer comes with a tiled one from the HAL to decode into (`DecodeBuffers` in `codec2/service/PcOutputBlocks.cpp`, reused for the stream, about as many as the decoder keeps references), and the bridge copies each frame into the app's buffer with the GPU's video processor (`Copier` in `codec2/bridge/src/lib.rs`, VA-API VPP, before the frame goes out; #125; the decoder's surface of each decode buffer and the video processor's of each app buffer are made once and kept for the stream, #472). AMD's VA driver writes linear buffers as they are: no copy there. `logcat -s pc_vadec` says `linear buffers get their frames through the video processor` when the driver is Intel's, and `PcOutputBlocks` logs both layouts. H.264 and HEVC input may end with zero bytes after its last NAL unit (ExoPlayer's MPEG-TS samples, as HLS live TV apps play, end with the first zero of the next start code): the bridge takes them as read, where the decoder failed every picture with `No NAL found` and the app showed "could not decode the video" (#531). An encoder's input surface (screen recording) comes
  from the framework (`debug.stagefright.c2inputsurface=-1`): there is no OMX to ask for it. On i965 (Braswell and other older Intel GPUs) the screen's RGB frames go to NV12 through the driver's video processing with no background color: with one, i965 cleared the target with the blitter while the conversion was drawing it, and the top of some frames of a screen recording came out black (#547). A multi-touch screen is declared on every PC (with `faketouch`), so the Play Store lists the apps and games that require one; the key mapper plays their touches from the keyboard and mouse.

</details>

## Displays

- **Multi-monitor:** extended displays align side-by-side left-to-right (custom layout remembered per monitor set); **Mirror built-in display** preserves aspect ratio.
- **External display only:** **Settings > Display > Use only the external display** turns off the laptop panel at boot while an external monitor is connected (falls back safely if unplugged).
- **Legacy GPUs:** older non-atomic KMS drivers (`radeon` HD 5000/6000, `amdgpu.dc=0`) are driven via legacy page-flipping.

<details>
<summary>Technical details (<code>drm_hwcomposer</code>, overlay planes, DCE 8 cursor & legacy KMS)</summary>

- **Displays**: `drm_hwcomposer` opens every DRM card; the internal screen paces SurfaceFlinger on two screens.
  Settings > Connected devices > External displays shows the **Mirror built-in display** switch on every tab, the
  built-in one and each external display (`Settings.Secure.mirror_built_in_display`, global). The display manager
  switches extend and mirror while the cable stays in; mirrored output keeps the aspect ratio (letterbox) (#242).
  Extended displays stand **side by side**: each new display goes to the right of the rightmost one, aligned at the
  top, left to right in the order they are connected (Android puts the second one above the first). The pointer and
  dragged windows cross through the right edge (`DisplayTopology.addDisplay` in frameworks/base). An arrangement
  moved in Settings > Connected devices > External displays is saved for that set of monitors and wins the next
  time they are connected.
  Settings > Display > **Use only the external display** (`persist.sys.pc.display.external_only`) turns the built-in
  screen off: when `drm_hwcomposer` starts with a monitor connected it does not attach the built-in panel (it turns
  it off), so the monitor is the primary display, with its own size and touch screen. It applies at the next restart,
  with the monitor connected. With no monitor at that start, or when the last one is unplugged, the built-in panel is
  used, so the PC is never left without a screen (#283). The service waits up to 3 s at start for a monitor that
  shows up late (USB-C, docks) before it gives the primary slot to the panel. It sets `vendor.pc.display.primary_is_monitor`
  (1 when the primary display is a monitor, 0 when it is the PC's own panel): the display type is internal for the
  primary either way, so Settings lists the default display under External displays, and the window manager lets
  it rotate with the accelerometer, only when that property says it is a monitor (a Steam Deck's panel is not listed).
  **Overlay planes** (`ro.vendor.hwc.use_overlay_planes`, #351): off (`0`) in the build until they are tested on AMD
  DCN 2.1 (Renoir) and DCN 3.5 (ROG Flow Z13); 20261215-1116 shipped `panel` and the Z13 hung or reset. With `panel`
  the PC's own panel (eDP, LVDS, DSI) shows layers on the display's overlay planes while it is the only display, so a
  full-screen video or game, the wallpaper and the bars are scanned out as they are and the GPU draws again only the
  layers that change. Windows with shadows or rounded corners, and the layers between them, are still drawn by the
  GPU into one layer (SurfaceFlinger asks for that), and a layout the display refuses in its test commit falls back
  to the GPU in the same validate. A refused
  layout is not tested again for 16 frames, twice as long after each further refusal (up to 2048 frames), and four
  refused layouts in a row hold every overlay layout back the same way. A layout that needs a modeset is refused, never
  shown with one. On amdgpu at most 4 planes go to one screen (the display core's limit), the cursor plane included
  when the display core draws the pointer as an overlay, so the panel uses the primary plane and 2 overlay planes and
  keeps a slot for the pointer. The pointer goes on the cursor plane or is drawn by the GPU, never on an overlay
  plane. To test without a new build, as root: `setprop vendor.hwc.drm.use_overlay_planes panel` (it applies from
  the next frame; `setprop vendor.hwc.drm.use_overlay_planes ""` goes back to the build's value). With a second
  display every screen uses only the primary and cursor planes: amdgpu's overlay planes serve any screen from one
  pool of display pipes, and on AMD Renoir the taskbar of a second monitor on an overlay plane vanished whenever that
  screen stood still. When displays come or go, `drm_hwcomposer` asks every display to compose again, so the panel
  gives its planes back before a new monitor turns on. A commit with layers on planes that fails makes the GPU compose
  the whole next frame at once. A screen of another GPU than the renderer never uses overlay planes. `0` keeps the
  primary and cursor planes everywhere, `1` (drm_hwcomposer's default) uses overlay planes on every display.
  **Cursor plane** (`vendor.hwc.drm.cursor_plane`, #279): the pointer goes on the display's cursor plane, except on
  AMD GPUs whose display engine is DCE 8 under amdgpu (Kaveri, Kabini, Mullins, Bonaire, Hawaii): their cursor plane
  draws the pointer with artifacts, so the GPU draws the pointer with the other layers. `drm_hwcomposer` asks amdgpu
  for the GPU family at start (CI or KV are DCE 8, no other family is) and logs it under `logcat -s drmhwc` ("the
  cursor plane draws the pointer badly on this display engine"). To test, as root:
  `setprop vendor.hwc.drm.cursor_plane 0` never uses the cursor plane, `1` always does where the driver has one, and
  `auto` or `""` (the default) follows the DCE 8 rule. It applies from the next frame.
  **Legacy KMS** (#519): drivers without atomic modesetting, radeon (every AMD GPU before GCN, such as the Radeon HD
  5000 and 6000 series) and amdgpu with `amdgpu.dc=0`, are driven with `drmModeSetCrtc` and `drmModePageFlip`
  (`DrmLegacyCommitSink` in our `drm_hwcomposer`). Before, `drm_hwcomposer` dropped such a GPU and the system ran on
  the 1024x768 headless display with a black screen. Only the primary plane is used: the GPU draws the pointer and
  every layer into one frame, and a commit returns once its page flip is on the screen. radeon (R600 and newer) and
  amdgpu's DCE code scan out the RGBA frame as it is; another legacy driver gets it converted to XRGB8888 by the CPU.
  `logcat -s drmhwc` says "has no atomic modesetting" for such a GPU.

</details>

## Processor requirements

- **Processor**: Android's x86_64 build needs SSSE3, SSE4.1, **SSE4.2** and **POPCNT** (Intel Core 1st
  generation or newer, AMD Bulldozer or Jaguar or newer). A Core 2 starts the kernel and then panics when
  `init` meets an unknown instruction (`Attempted to kill init! exitcode=0x00000004`).
- **TSC on the Samsung Chromebook 3** (#425, DMI `GOOGLE Celes`, Braswell N3060): the kernel marks the TSC of
  every Atom SoC reliable, which turns off the clocksource watchdog. On this board `CLOCK_MONOTONIC` went back a
  few milliseconds at a time (`Binder ... took 18446744073709551615ms` in logcat, once a system_server crash in
  `AttributedOp.finishOrPause`). Kernel patch `0078` leaves its TSC under the watchdog (the ACPI PM timer, HPET is
  off on Braswell): when the two cores' TSCs disagree, the kernel logs `Marking clocksource tsc unstable due to
  inter CPU skew` and moves to `acpi_pm`. On older kernels `tsc=watchdog` in the startup menu's kernel options
  does the same.

## Early CPU microcode

Intel and AMD CPU microcode is packed into `initrd.img` and loaded by the kernel at early boot (check with `dmesg | grep microcode`; disable with `dis_ucode_ldr`).

<details>
<summary>Build & verification details (<code>fetch_microcode.sh</code>)</summary>

The CPU's own microcode is loaded by the kernel at the first stage of boot (#422: an Atom x5-Z8500 ran revision 0x358
with 0x368 available and the kernel said "x86/CPU: Running old microcode"). `CONFIG_MICROCODE=y` and
`CONFIG_BLK_DEV_INITRD=y` are set in `kernel/fedora-7.2.config` (Intel and AMD are both under `CONFIG_MICROCODE`
in 7.2; late loading is off).

`kernel/fetch_microcode.sh` downloads pinned releases (Intel `microcode-20261110` from
Intel-Linux-Processor-Microcode-Data-Files, AMD `amd-ucode` of linux-firmware `20261124`, sha256 checked) into
`out/microcode/` (`PC_MICROCODE_DIR`); nothing of it is committed. `build_initrd()` in `iso/build_iso.py` writes an
uncompressed cpio with `kernel/x86/microcode/GenuineIntel.bin` and `AuthenticAMD.bin` and puts it in front of the
gzip'd cpio, so `initrd.img` stays one file: the ISO, the installer, the updates and the patches carry it and no GRUB
entry changed. The initrd is not covered by Secure Boot, which only signs the kernel and GRUB. The microcode itself is
checked by the CPU. Intel's license (`out/microcode/LICENSE.intel-ucode`) allows redistributing the binaries.

On a machine: `dmesg | grep microcode` shows `microcode: Current revision: 0x... -> 0x...` (or "updated early to") and
no `Running old microcode` taint line; `cat /sys/devices/system/cpu/cpu0/microcode/version` shows the new revision.
`dis_ucode_ldr` on the command line turns it off.

</details>
