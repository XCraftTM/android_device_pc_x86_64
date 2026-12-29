Step-by-step build instructions for the full LineageOS 24.0 PC image, standalone kernel builds, Mesa host tools, and Waydroid images.

**Contents**

- [Build](#build)
- [Building everything in one command](#building-everything-in-one-command)
- [Building the kernel](#building-the-kernel)
- [Trying a kernel without building Android](#trying-a-kernel-without-building-android)
- [Mesa host tools](#mesa-host-tools)
- [Waydroid images](#waydroid-images)

---

## Build

```sh
# once: your Secure Boot key pair (see "Secure Boot keys for your build") and Fedora's shim
device/pc/pc_x86_64/secureboot/make_keys.sh           # -> $PC_SECUREBOOT_KEYS (default ../keys)
device/pc/pc_x86_64/secureboot/fetch_shim.sh          # -> out/secureboot/shim
# once: host tools for Mesa's Intel drivers (needs llvm22-devel clang22-devel libclc22-devel
# libclc22-spirv spirv-llvm-translator22-devel on Fedora 45)
meson setup ... external/mesa3d  # see "Mesa host tools" below
# once: Rust for NVK (see "Mesa host tools")
rustup target add x86_64-linux-android i686-linux-android && cargo install bindgen-cli cbindgen
device/pc/pc_x86_64/kernel/stage_firmware.sh          # /lib/firmware -> vendor/pc/firmware
device/pc/pc_x86_64/kernel/build_kernel.sh            # -> out/kernel-pc (modules signed with your key; builds Broadcom's wl, the FaceTime HD driver, the Surface IR camera driver and KernelSU's module too)
device/pc/pc_x86_64/kernel/fetch_microcode.sh         # -> out/microcode, the early CPU microcode build_iso.py puts in the initrd
source build/envsetup.sh && lunch lineage_pc_x86_64-cp2a-userdebug && m systemimage
python3 device/pc/pc_x86_64/iso/build_iso.py out/lineage-pc.iso   # signs GRUB and the kernel with your key
```

Host tools: AOSP's prebuilts plus `grub2-mkimage` (Fedora's grub2 2.12 with `--sbat`), `sbsign`/`sbverify`
(sbsigntools), `openssl`, `xorriso`, `mtools`, `dosfstools`, `curl`, `rpm2cpio` and `cpio`.

On a 32 GB machine Soong's analysis needs help: a large zstd zram, `GOGC=50 GOMEMLIMIT=20GiB`, and the
`PRODUCT_SOURCE_ROOT_DIRS` exclusions in `device.mk` (other platforms' trees).

## Building everything in one command

The maintainers run the whole chain with one script, `build-all.sh`. It lives in a private build kit (it also
checks files that are not public: Google's binaries and the signing keys), so it is not in this repository. What it
does is these public steps, in this order, from the top of the tree:

```sh
repo sync -c --no-tags                                            # then, if you have a kernel/pc clone of your own: mv kernel/pc kernel/pc.old first
device/pc/pc_x86_64/patches/apply.sh                              # patches for projects we do not fork
device/pc/pc_x86_64/kernel/stage_firmware.sh                      # firmware for vendor/pc/firmware
device/pc/pc_x86_64/kernel/build_kernel.sh                        # kernel, signed modules, wl, facetimehd, vd55g0, xone, kernelsu
device/pc/pc_x86_64/kernel/fetch_microcode.sh                     # early CPU microcode for the initrd
device/pc/pc_x86_64/browser/fetch_chromium.sh                     # default browser (needs your PC_CHROMIUM_CERT)
device/pc/pc_x86_64/a11y/fetch_a11y.sh                            # BackTalk and eSpeak NG
device/pc/pc_x86_64/secureboot/fetch_shim.sh                      # shim and MokManager
packages/apps/PcWayland/x11/build_bundle.sh                       # out/pc-x11, built in a Fedora container (podman); run before m
device/pc/pc_x86_64/firmware/build_fwupd.sh                      # out/pc-fwupd (fwupd and fwupdx64.efi), same container; run before m
source build/envsetup.sh && lunch lineage_pc_x86_64-cp2a-userdebug && m systemimage
python3 device/pc/pc_x86_64/iso/build_iso.py --system out/target/product/pc_x86_64/system.img out/lineage-pc.iso
python3 device/pc/pc_x86_64/iso/make_update.py update out/lineage-pc-update.tar --system out/target/product/pc_x86_64/system.img \
    --flavor microg --bootloader --version "$(date +%Y%m%d-%H%M)"   # the OTA, signed with your Secure Boot key
```

Run `build_bundle.sh` before the system build: `device.mk` reads `out/pc-x11` while Soong analyses the tree, and a
missing bundle does not fail the build, the image just comes out without X11 apps. The same holds for the kernel
modules, the firmware, Chromium, the a11y apps and firmware updates (`out/pc-fwupd`, see [Firmware updates](Updates-and-Firmware#firmware-updates)).
Check each one inside the image before you use it.

## Building the kernel

- **Source:** `kernel/pc` is plain linux-stable at the tag our kernel uses, with no commits of ours. `local_manifest.xml`
  pulls it (`kernelorg` remote, project `linux`, `refs/tags/v7.2.15`, `clone-depth="1"`), so `repo sync kernel/pc`
  gives the same tree the release builds use.
- **Our changes:** `kernel/patches/*.patch`, the linux-surface sets from `external/linux-surface/patches/7.2` and
  `kernel/patches-on-surface/*.patch`. `build_kernel.sh` applies them to `kernel/pc` at build time and puts the touched
  files back to upstream first, so the source stays at the tag and a rebuild starts clean.
- **Config:** `kernel/fedora-7.2.config`, AOSP's `android-base.config`, `kernel/pc.config` and `kernel/config.d/*.config`,
  merged in that order.
- **Security modules:** `CONFIG_LSM="landlock,selinux"` (#229), in the order of GKI's list. Landlock is what
  Chromium's sandbox asks for; lockdown, yama, integrity, bpf and ipe are built but not started.
- **Key:** modules are signed with your Secure Boot key. Make it once with `secureboot/make_keys.sh`, which writes to
  `$PC_SECUREBOOT_KEYS` (default `../keys`). The build stops without it.
- **Command:** `device/pc/pc_x86_64/kernel/build_kernel.sh` from the top of the tree (`config` only writes the
  `.config`). Outputs go to `out/kernel-pc`: `arch/x86/boot/bzImage` and `modules-install/lib/modules/<release>`,
  including Broadcom's wl, the FaceTime HD driver, the Surface IR camera driver and KernelSU's module.

## Trying a kernel without building Android

The kernel builds without the Android tree, on any Linux machine (an ARM one too, cross-compiling); then
`iso/remaster_iso.py` puts it and its modules into an ISO, without root. The ISO's `system.img` has to be ext4, as
`build_iso.py` writes it: the official ISOs carry it as EROFS (half the download), which `remaster_iso.py` cannot edit
(it changes the image with debugfs), so remaster an ISO built from the same tree:

```sh
# the tree build_kernel.sh expects: kernel/pc (the kernel source as a git repository),
# kernel/configs/b/android-6.12/android-base.config, external/linux-surface/patches/7.2, this repository
# in device/pc/pc_x86_64. On aarch64, also ARCH=x86_64 KERNEL_CLANG=/usr/bin (Debian's clang 18 does).
PC_SECUREBOOT_KEYS=~/keys device/pc/pc_x86_64/kernel/build_kernel.sh all
sbsign --key ~/keys/pc-secureboot.key --cert ~/keys/pc-secureboot.crt \
    --output bzImage.signed out/kernel-pc/arch/x86/boot/bzImage
device/pc/pc_x86_64/iso/remaster_iso.py lineage-pc.iso lineage-pc-test.iso \
    --kernel bzImage.signed --key ~/keys/pc-secureboot.der \
    --modules out/kernel-pc/modules-install/lib/modules/<release>
```

It replaces the kernel, and the modules in `system.img` with their indexes (`modules.dep`, `.alias`,
`.softdep`, `.load`, written as the Android build writes them: run on the official kernel's own modules,
it gives back the official files byte for byte). Everything else stays: boot records, volume name, date
and UUID, GRUB and its menu. A change on the Android side still needs the Android build.

With Secure Boot on, GRUB is still the official one: `--key` puts your key beside it as
`ENROLL_THIS_KEY_TOO_kernel.der`, and `SECURE_BOOT.txt` says to enroll both in MokManager. Without
`--key`, the kernel must be signed with the key that signed the ISO's GRUB. A system installed from this
ISO still takes the official updates, which put the official kernel back.

## Mesa host tools

Mesa 26's Intel drivers precompile OpenCL shaders with `mesa_clc` and `vtn_bindgen2`. Build them on the
host from `external/mesa3d` (LLVM 22, `-Dmesa-clc=enabled -Dinstall-mesa-clc=true`, every driver off)
and copy both binaries to `prebuilts/mesa-build-deps/`, which aospext puts on the PATH. NVK uses them too.

NVK (NVIDIA's Vulkan driver, `nouveau` in `BOARD_MESA3D_VULKAN_DRIVERS`) has its compiler (NAK) and image layout
library (NIL) in Rust. aospext runs `rustc --target x86_64-linux-android` (and `i686-linux-android` for the 32-bit
build) from `~/.cargo/bin` (`RUST_BIN_DIR` changes it), so the build host needs rustup's Rust 1.82 or newer with
both targets, `bindgen` 0.71.1 or newer (it finds the prebuilt clang's libclang through its `llvm-config`) and
`cbindgen` 0.25 or newer, both in `~/.cargo/bin`. Meson downloads the crates NAK uses (`syn`, `proc-macro2`,
`quote`, `unicode-ident`, `paste`, `rustc-hash`) from crates.io on the first configure; for a build without network,
run `meson subprojects download syn-2-rs proc-macro2-1-rs quote-1-rs unicode-ident-1-rs paste-1-rs rustc-hash-2-rs`
in `external/mesa3d` once (git ignores them). The Rust standard library inside NVK unwinds with `libunwind`, which
aospext links in statically.

## Waydroid images

`lineage_waydroid_x86_64-userdebug` builds the system and vendor images for Waydroid, the Android container that runs
on a Linux desktop, with this tree's desktop apps, Mesa and VA-API stack (contributed by jimed-rand, #598). It has no
kernel, no firmware and no installer, and the PC builds don't change. Add `local_manifest_waydroid.xml` to
`.repo/local_manifests/` next to the usual one for Waydroid's HALs and init helpers, run `repo sync`, then
`patches/apply.sh --waydroid` (it also applies `patches/waydroid/`), then `lunch lineage_waydroid_x86_64-userdebug` and
`m systemimage vendorimage`. The board files are in `waydroid_x86_64/`. microG comes in with `WITH_MICROG=true`.
This target isn't built or published by the project, so it may need fixes on a new tree.

---

**Related pages:** [Sources & Projects](Sources-and-Projects) · [Secure Boot keys for your build](Security-and-Root#secure-boot-keys-for-your-build) · [Testing your own patches (developer keys)](Updates-and-Firmware#testing-your-own-patches-developer-keys)
