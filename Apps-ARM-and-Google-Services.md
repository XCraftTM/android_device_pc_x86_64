microG and Google apps add-ons, ARM translation (Berberis & Houdini 14), per-app Mobile mode device profiles, Games hub and Key Mapper, default Chromium browser, and accessibility screen reader/TTS.

**Contents**

- [Google services](#google-services)
- [ARM apps](#arm-apps)
- [Mobile mode: device profiles (Settings > System > Device for Play Store)](#mobile-mode-device-profiles-settings--system--device-for-play-store)
- [Games](#games)
- [Default browser](#default-browser)
- [Screen reader and speech engine](#screen-reader-and-speech-engine)

---

## Google services

Every official ISO and OTA ships with **microG** and **F-Droid** built in. Google apps are installed as clean overlay **add-ons** rather than separate ISOs:

| Add-on | What it provides | How to get it |
|---|---|---|
| `microG` (built-in) | GmsCore, GsfProxy, FakeStore, F-Droid, SafetyNet/DroidGuard, Passkeys | Included in every ISO |
| `google-apps` | Google Play services, Play Store, desktop Chrome, Google WebView, Gboard, Camera, Photos, Digital Wellbeing, Family Link | **Include Google apps** in Installer, First-run setup, **System updates > Add-ons**, or place the matching zip in `lineage-pc-addons/` on a live USB |
| `chrome` / `webview` | Standalone Chrome or Google WebView over microG | **System updates > Add-ons** (auto-removed if `google-apps` is installed) |
| `gemini` | Google app (Gemini), Magic Pointer, AICore, System Intelligence (requires `google-apps`) | **System updates > Add-ons** |
| `none` (`no-google.zip`) | Hides microG completely (no Google services) | Built with `addons/make_addon.py none` |

- Removing `google-apps` cleanly restores microG (strict signature check + automatic cleanup of Google Play services data).
- On a Google apps install, **Diagnostics** includes a Google certification page showing your GSF Device ID.

<details>
<summary>Technical details (add-ons, live USB zips, <code>make_addon.py</code>, overlays, Gboard, Family Link & Chrome native services)</summary>

The public build has microG (GmsCore, GsfProxy, FakeStore) and F-Droid from
[LineageOS for microG's vendor/partner_gms](https://github.com/lineageos4microg/android_vendor_partner_gms);
its `vendorsetup.sh` downloads the APKs and checks their signatures. LineageOS 24 lets only microG's
GmsCore spoof Google's signature (`MicrogUtils`). SafetyNet and DroidGuard are on from the start
(`patches/vendor/partner_gms/0001`): with them off, YouTube's playback check failed and videos stopped after
60 seconds. Passkeys on another device (QR code and Bluetooth) work: the framework overlay names Google Play
services' `RemoteService` as Credential Manager's hybrid service (microG declares one with the same name), #91.

**Google apps edition.** A builder with the files can build with Google's apps instead: the optional,
local-only `vendor/gbos-local` (made by the builder from a GoogleBook OS image they own, never published)
adds Google's services, Play Store and the rest when the build runs with `WITH_GMS=true`.
`lineage_pc_x86_64.mk` then skips microG, as the package names are the same. Without the folder or the
flag, nothing changes.

**Google apps as an add-on (one ISO, one OTA).** There is one ISO, `lineage-pc-combined-<stamp>.iso`, with microG built
in. The Google services are an add-on, `google-apps`, added from System updates (Add-ons) like the Chrome add-on, or
from the first start setup's page. 20261216-1607 was the last release with a Google apps OTA; since then there is one
OTA, the microG system, for every install: on a Google apps edition install the System updates app downloads that OTA together with the
`google-apps` add-on made for the same build and applies both at once, so the first start of the new system already
has Google Play services, the Play Store, Chrome and the Google apps, with the same Google device ID and Play Store data
(docs/UPDATES.md, "One update for every edition"). `make_addon.py google-apps --from DIR --version V --build B -o ZIP` makes it
from the same reference folder as the Google apps edition (`GOOGLE_REF`, `~/android/gbos-ref`). It holds everything the
Google apps edition has beyond microG, so the ISO plus the add-on is the Google apps edition: Chrome and its
library, Google's Android System WebView, the Google Play services APEX, the Services Framework, the Play Store, ConfigUpdater, the Googlebook's apps
(Camera, Photos, Clock, Calendar, Calculator, Text, Viewer, Gboard, TalkBack, Google's voice), the edition overlay
config, and their permission files: the privileged allowlists (`privapp-permissions-google-p.xml`, `-se.xml`, the
Clock's and Gboard's, without which a priv-app stops system_server at boot, the 20261209-1019 boot loop), split
permissions, sysconfig, default permissions and preferred apps (`GOOGLE_APPS_DESTS`). It hides `GOOGLE_APPS_HIDDEN` with whiteouts: microG (same
package names, so signature spoofing has nothing to spoof), our Chromium, and the open apps the Googlebook's replace
(Aperture, Text, Calculator, Clock, Etar, Glimpse, PcViewer, LatinIME, BackTalk, eSpeak). Chrome also has its own add-on `chrome`,
for microG users who want only the browser, and the WebView its own add-on `webview` (below); neither stacks with
`google-apps`: pc-installd removes the `chrome` and `webview` add-ons in the same apply that installs `google-apps`,
refuses them (`addon_included`) while `google-apps` is in, and the System updates list does not offer them then.
Removing `google-apps` later takes Chrome and the WebView with it and does not bring those add-ons back: they show up in
the list again as add-ons to add.

**Google's WebView (#584).** `make_addon.py webview --from DIR --version V -o ZIP` makes the `webview` add-on from the
same reference folder: `product/app/WebViewGoogle/WebViewGoogle.apk` of the Googlebook image (`WEBVIEW_FILES`, also part
of `google-apps`), with the APK's versionName as V. It hides nothing, so microG keeps working. The Googlebook's WebView
is the standalone one (`com.google.android.webview`, x86_64 libraries in the APK, no `uses-static-library`): it does not
need Chrome's `TrichromeLibrary`, so its version does not have to match Chrome's, and it needs no Google Play services.
Every edition's framework lists it as the first WebView provider (`vendor/lineage` overlay
`config_webview_packages.xml`, its signature the APK's certificate, SHA-256 `6faf3c41...ba6fe5`); AOSP's `com.android.webview`
stays in the system. `WebViewUpdateServiceImpl2` takes the first installed provider marked `availableByDefault` as the
default when system_server starts, and uses it unless the person picked another one in Developer options (the
`webview_provider` setting is written only by that choice), so after the restart the add-on asks for, Google's WebView is
the WebView of every app; a system app passes the signature check either way. When the add-on goes, the next start has no
Google WebView in the system and AOSP's is the default again (an update of Google's WebView installed later from a store
stays as a normal app with Google's signature, and the framework keeps using it as long as it is installed). The add-on carries `product/etc/pc-addons/google-apps/addon.json`: pc-installd and the System
updates app read that folder first and tell the edition `microg`, so the install keeps getting the microG update
(the Google apps stay at the add-on's version, updated by a newer add-on; the Play Store updates the rest).
`/data` is not touched: the Google device ID (the GSF android_id in Google Play services' `gservices.db`) survives the
add-on's updates, OTAs and a restart. The add-on alone is refused on an install that already is the Google apps
edition; it goes in there only with the microG OTA. `--build` (the system's `ro.system.build.date.utc`) goes into
`addon.json`: an OTA takes along only the add-on made for its own build.

**Gemini and Magic Pointer (owner, 2026-12-29).** `make_addon.py gemini --from DIR --version V -o ZIP` makes the
`gemini` add-on, opt-in, for an install that has the `google-apps` add-on. It adds seven priv-apps of the Googlebook
image (`GEMINI_APPS`, about 800 MiB), Google-signed and updated by the Play Store: the Google app in its Pixel build
(`com.google.android.googlequicksearchbox`, "Satin", which holds Gemini and is the assistant there), the Gemini app
(`com.google.android.apps.bard`, a launcher that opens Gemini in the Google app), Magic Pointer
(`com.google.android.desktop.gpointer.app`, "gPointer"), Google's AICore stub (`com.google.android.aicore`, which the
Play Store replaces with the real on-device model service), Android System Intelligence (`com.google.android.as`),
Private Compute Services (`com.google.android.as.oss`) and Desktop System Intelligence
(`com.google.android.desktop.alai`). It hides nothing. Next to them:

- `product/etc/permissions/privapp-permissions-pc-gemini.xml`, written by `make_addon.py` from the Googlebook's own
  allowlists (`GEMINI_ALLOWLISTS`: `privapp-permissions-google-p.xml`, `velvet_app-privapp-permissions.xml`,
  `privapp-permissions-android-desktop-common.xml`), every entry for those packages (91 permissions). The add-on
  carries it even though `google-apps` has part of it, so `gemini` without `google-apps` still starts; `make_addon.py`
  refuses to make the add-on when a privileged app has no entry (`ro.control_privapp_permissions=enforce` would stop
  system_server).
- `product/etc/sysconfig/pc-gemini.xml` (`editions/pc-gemini.xml`): the features a Googlebook declares for them
  (`GEMINI_EXPERIENCE`, `GEMINI_INTELLIGENCE_EXPERIENCE`, `NEXT_GENERATION_ASSISTANT`, `contextual_cursor`,
  `CONTEXTUAL_SEARCH`, `CONTEXTUAL_SEARCH_LIVE_TRANSLATE`, `com.google.desktop.AICORE_CROS_GPU`) and the users each app
  goes to, as on a Googlebook (the headless user 0 gets Magic Pointer, AICore, Desktop System Intelligence, and the two
  intelligence apps the Googlebook names for nobody in particular). It also names the full users for
  PcDisplayCapture (below).
- `product/etc/pc-addons/gemini/addon.json`, the add-on's folder, and `"requires": ["google-apps"]` in `addon.json`.

pc-installd reads `requires` (PcInstaller `addon.c`): it refuses `gemini` while `google-apps` is not installed
(`addon_requires`), and removing `google-apps` takes `gemini` with it in the same call. System updates does not offer
the `gemini` add-on (`requires` in its `updates.json` entry) until `google-apps` is installed.

The Google edition's framework overlay (`editions/PcGoogleViewerFrameworkOverlay`, on with `google-apps`) names the Google
app as `config_defaultAssistant`, `config_defaultContextualSearchPackageName` and the AppFunctions agent, AICore as the
on-device intelligence services, and Android System Intelligence as `config_systemUiIntelligence` and the on-device
speech recognition service, as the Googlebook's overlays do. Without the `gemini` add-on those packages are not there
and nothing changes; with it the role controller makes the Google app the assistant of every person who has not picked
another one. The notification assistant stays Android's own (the Googlebook names Android System Intelligence; without
the add-on that would leave the edition with none). The input folder holds Google's files at the image's paths
(`product/priv-app/...`, `product/etc/permissions/...`) and stays on the build machine (`vendor/pc-gemini-local`, never
in a repository).

Magic Pointer reads the screen through a display capture service a Googlebook has in its system. Ours is
[PcDisplayCapture](https://github.com/mateusseiboth/android_packages_apps_PcDisplayCapture): the same package
(`com.google.android.desktop.display_capture_service`, system user, platform signature), permission and interface
(`IDisplayCaptureService`/`IDisplayCaptureCallback`), answering only Magic Pointer signed by Google. It is in every
system but installed for nobody (its sysconfig names only the demo user type, which these PCs never create) until
`pc-gemini.xml` adds the full users. SystemUI opens Google's pointer first when it is installed (Meta+G and shaking the
pointer, see [Smart pointer](Desktop-and-Customization#smart-pointer)), with Google's launch extras (`extra_entry_point`, `extra_display_id`,
`extra_cursor_x/y`). SystemUI also has the status service Magic Pointer reports to
(`com.google.android.systemui.contextualcursor.ui.app.ContextualCursorService`, interface
`IContextualCursorService`, permission `BIND_STATUS_SERVICE`), which accepts only Magic Pointer signed by Google and
shows its chip in the status bar (frameworks/base `pc`).

**Removing the Google apps brings microG back clean.** microG and Google's apps share three package names
(`com.google.android.gms`, `com.google.android.gsf`, `com.android.vending`), and the add-on only switches which copy the
system has. The Play Store updates Google Play services and itself into `/data`, signed with Google's key and newer than
microG; AOSP keeps such an update over a new system copy whenever the update is newer, and checks its signature only
against the package's last signature, not the new copy's (`InstallPackageHelper.scanPackageForInitLI`,
`PackageManagerServiceUtils.verifySignatures`). So after removing the add-on Google Play services and the Play Store kept
running from `/data` over microG, and Google's "device not certified" notification showed up after every restart.
`rootdir/pc-gms-signature.xml` (`/product/etc/sysconfig`, every edition) lists the three names with
`require-strict-signature`: PackageManager then compares an update with the system's copy, and at the first boot
without the add-on it deletes the Google-signed updates ("Updated system app mismatches cert on /system", "Deleting
invalid package") and brings microG's copies back. With the add-on in, the system's copies are Google's and the Play
Store's updates still match. The cost is a signature check of those updates in `/data` at each boot. PackageManager keeps
the data of a system app whose signature changed ("signature changed; retaining data"), so
`rootdir/pc-google-services-data.sh` (when the boot completed) clears the three packages' data for every user with
`pm clear`, as "Clear storage" in Settings does, once: `/data/vendor/pc-addons/google-play-services` marks the boots
where microG is hidden (`/system/product/priv-app/GmsCore` missing), and at the first boot with microG visible again the
data goes and the mark too. PackageManager also clears the credential-encrypted data of a person who has not signed in
yet (it finds the folder by its inode). An install whose add-on went away before this existed is checked once
(`microg-checked`): Google Play services' module folder in device-encrypted storage
(`/data/user_de/<user>/com.google.android.gms/app_chimera`, which microG never makes) means its data is still there.
A Play services module update staged as an APEX (`/data/apex/active/com.google.android.gmssystem@*.apex`) is deleted
too: apexd no longer activates it without the add-on's copy. The Google accounts stay in Android's account list; microG
asks to sign in again. The other Google apps follow AOSP: one the Play Store never updated goes away with its data, and an
updated one (Chrome, Photos...) stays as an ordinary app the person can uninstall. Erase all data (Settings > System >
Reset options) clears all of it too: pc-init formats the data on the next boot (see [Factory reset](Installation-and-Setup#factory-reset), #531).

**Google apps right from the installer.** The installer's install screen has **Include Google apps** (live installs;
on by default only when the stick has the add-on, below). With it on, the new install gets the `google-apps` add-on in its `addons/` before its first start,
the same file System updates writes, so the first start has the Play Store and the Google apps and every OTA keeps
them. The installer takes the add-on made for the live ISO's build only: from the stick when `lineage-pc-addons/` has
it (below), else downloaded from the online list (needs the internet in the live session; without it the screen says
so and the install can go on without them). PcInstaller README, "Include Google apps".

**Google apps in the live session.** Put the add-on zip of the same release as the ISO, as downloaded
(`google-apps-<release>-<build>.zip`, such as `google-apps-20261226-1213-1798313910.zip`, from
`https://download.capivapp.com.br/addon/`, the `url` of the `google-apps`
entry in lineage-pc-updates' `updates.json`; do not unpack it), in a folder `lineage-pc-addons` at the root of the
stick:

- **Ventoy:** the exFAT partition that holds the ISO file, next to the ISO.
- **Rufus in ISO mode** (or any stick where the ISO's files were copied to a FAT32 or exFAT partition): the root of
  that partition, next to the `lineage` folder.
- **A stick written with dd, Etcher or Rufus in DD mode** (read-only ISO 9660): a second USB stick, FAT32 or exFAT,
  plugged in before power-on, with the `lineage-pc-addons` folder at its root.

Every live boot then has Google Play services, the Play Store and the Google apps: pc-init finds the zips (name order,
up to 8 layers), reads `addon.img` and `addon.json` (stored, as `make_addon.py` writes them) and mounts each image
read-only straight from its bytes in the zip (a loop device with `lo_offset`/`lo_sizelimit`, through the page cache),
laid over the live system with overlayfs like an install's `addons/`. Nothing is written to the stick. A zip whose
`addon.json` names another `build` than the live system's `ro.system.build.date.utc` is left out (`pc-init: ... left
out: made for build ...` in the boot log), so the zip must be the one released with that ISO; one that names no build
goes in. `pc.addons=0` on the kernel line (GRUB, `e`) boots without them. The live user data is RAM, so every live boot
is a first start: Android scans and optimizes the Google apps each time (a slower first minute) and Google Play
services gets a new device ID each boot. That device ID is not registered with Google, which leaves about a day of
use before the Play Store may ask for certification: enough to test; registering it
(https://www.google.com/android/uncertified) only lasts with the persistent live USB below. The installer copies the
same zip into a new install when the switch is on. With the add-on `/` is an overlay without a device, so pc-installd
finds the live system through the loop device of `<folder>/system.img` (`loop/backing_file`), and pc-disksd the same way.

A change of the layers is an upgrade for PackageManager, as an OTA is (#409): pc-init sets `ro.oem.build.fingerprint`
(no partition here sets it, and PackageManager digests it with the other partitions' fingerprints) to
`pc-layers/<count>/<hash>` of the mounted add-ons and patches (path, size, time), through the boot image ramdisk's
properties (`/second_stage_resources/system/etc/ramdisk/build.prop`). Without it PackageManager trusted packages.xml
after adding the add-on: the Play Store took the ABI of microG's FakeStore (none, same package name) and could not
load its libraries, and the people set up before never got the Google apps' default permissions. Without layers
the property stays unset. Google's Clock declares `original-package com.android.deskclock`, so over an install
where AOSP's DeskClock has run it takes DeskClock's package name and data; `rootdir/pc-clock-data.sh` (post-fs-data,
before any app) clears a user's `com.android.deskclock` data when its `alarms.db` is the other clock's.

Other choices are add-ons: ext4 images in the install folder's `addons/`, laid over the system by
`pc-init` with overlayfs (in name order; an update replaces the system and keeps them). Whiteouts in an
add-on hide microG. `addons/make_addon.py` makes them as zips:

```sh
device/pc/pc_x86_64/addons/make_addon.py none -o no-google.zip                  # no Google services
device/pc/pc_x86_64/addons/make_addon.py google --from DIR -o google-apps.zip   # Google's apps
device/pc/pc_x86_64/addons/make_addon.py google-apps --from DIR --version 20261216 --build 1797369844 -o google-apps.zip   # everything of the Google apps edition, Chrome included
device/pc/pc_x86_64/addons/make_addon.py webview --from DIR --version 149.0.7827.5 -o webview.zip   # Google's WebView alone, over microG
device/pc/pc_x86_64/addons/make_addon.py gemini --from vendor/pc-gemini-local --version 20261229 -o gemini.zip   # Gemini and Magic Pointer, over google-apps
```

Every edition declares `com.google.desktop.gms` (`rootdir/pc-desktop-gms.xml`), the feature a Googlebook declares
and Google's desktop apps require: with it the Play Store (or the Aurora Store on microG) offers and updates the
desktop Chrome instead of the phone one. The Google apps edition browses with that Chrome, taken from the Googlebook
image like the other Google apps, and leaves our Chromium out.
It also takes Google's desktop Camera (`com.google.android.desktop.camera`, `AL_Camera.apk`) from that image and leaves
Aperture out (#204); the microG edition keeps Aperture. Aperture does not rebind the camera for a preference change that
arrives before its first camera configuration, and takes the first camera of each facing as a main camera, so a
laptop's built-in webcam (front camera 100) shows up (#520, `patches/packages/apps/Aperture`).
The Googlebook's other own apps replace ours there too (#204, `GOOGLEBOOK_APPS` in `addons/make_addon.py`): Text
for PcTextEditor, Calculator for ExactCalculator, Clock for DeskClock, Calendar for Etar, Photos for Glimpse, and
Viewer (`com.google.android.desktop.backpack.client`) for PcViewer and Camelot; the framework overlays of Glimpse
and Aperture go with their apps. The microG edition keeps the open apps.
The keyboard is the Googlebook's Gboard (`com.google.android.inputmethod.latin`, `LatinIMEGoogleDesktopPrebuilt.apk`
in `/product/priv-app`, x86_64 libraries stored in the APK, #468) instead of the AOSP keyboard (LatinIME). Its
privileged permissions (the Googlebook's `privapp-permissions-android-desktop-common.xml` entry) are in
`editions/privapp-permissions-pc-gboard.xml`. No default needs setting. On a new install (the add-on in before the
first start) the input method service enables and selects the system keyboard marked default, Gboard, for every
person. Gboard declares `original-package com.android.inputmethod.latin` and its keyboard service is
`com.android.inputmethod.latin.LatinIME`: on a system that already ran with LatinIME, PackageManager keeps the old
name for Gboard on the first start with the add-on (`InstallPackageHelper.getOriginalPackageLocked`: the old package
was a system app and is gone), so there Gboard runs as `com.android.inputmethod.latin` with LatinIME's input method id
and stays the selected keyboard. That is why the allowlist names both packages: under the old name without it, that
first start would loop. The physical keyboard layout keeps following the keyboard's language either way (Gboard's subtypes
carry a locale, as LatinIME's did).
The Google apps edition also takes the Googlebook's Digital Wellbeing (`com.google.android.apps.wellbeing`,
`WellbeingPrebuilt.apk` in `/product/priv-app`, with `sysconfig/wellbeing.xml`, #357). Its privileged permissions are
in Google's `privapp-permissions-google-p.xml`, and `PcGoogleViewerFrameworkOverlay` sets `config_systemWellbeing`, so
it holds the system wellbeing role and Settings shows "Digital Wellbeing & parental controls" (a tile the app injects
under Security & privacy). It needs Google Play services: the microG edition has no Digital Wellbeing.
For Family Link it also takes the Googlebook's supervision app (`com.google.android.gms.supervision`,
`KidsSupervisionStub.apk` in `/product/priv-app`, #445), whose privileged permissions are in the same
`privapp-permissions-google-p.xml`. `PcGoogleViewerFrameworkOverlay` sets the two values a Googlebook sets:
`config_systemSupervision` (that app holds the `SYSTEM_SUPERVISION` role, which only a system app may hold, and
AppBindingService binds its supervision service) and `config_defaultSupervisionProfileOwnerComponent`
(`com.google.android.gms/.kids.account.receiver.ProfileOwnerReceiver`). After a person is set up, DevicePolicyManager
accepts only that component or the supervision app as profile owner, and SupervisionService turns supervision on
for either of them. With both empty, as on
microG and AOSP, a child account stalls on "Setting up supervision". The Family Link app the Play Store installs is
a plain user app on a Googlebook too and needs nothing more.
The same overlay makes Play services and the Play Store visible to every app (`config_forceQueryablePackages`
with `com.google.android.gms` and `com.android.vending` added to the AOSP entries), as the Googlebook's
`GoogleConfigOverlay` does (#683). Google's own apps such as Passwords (`com.google.android.apps.credentialmanager`)
and ConfigUpdater declare no `<queries>` for them: without it their `GooglePlayServicesUtil` check logs "requires
Google Play services, but they are missing" and Passwords opens an empty window. Android reads the list once, when
PackageManager starts; the overlay is immutable and on, so zygote has applied it by then. It only counts for system
packages, and microG is already queryable through its own manifest.

Android never asks which app to use there. Calendar, calculator, clock and gallery have one app each. For files,
the Googlebook's `preferred-apps/google-desktop.xml` makes Viewer the default for images, video, audio and PDF and
Text for text files; `editions/preferred-apps-pc-google.xml` (installed in every edition as
`/product/etc/preferred-apps/pc-google-apps.xml`, it sets nothing where Google's apps are missing) adds Viewer for
editing images and Calendar for calendar files. Android applies these files only when a person is set up:
`PcPreferredApps` (`editions/PcPreferredApps`, platform signed) applies them at the first start after an update
that changes them, for the people set up before, and only where Android would otherwise ask, so a choice a person
made stays. The same app, once per person, puts the accessibility shortcut's default (BackTalk on microG) back
when Android had stored an empty target (`ShortcutTarget`): Android does that at the first start when the default
service is not installed yet, and never reads an empty value as "use the default" again.

The share sheet's image editor and the file manager's quick viewer depend on the edition: two pairs of overlays in
`/system_ext/overlay` (`editions/PcViewer*Overlay` and `editions/PcGoogleViewer*Overlay`, plus
`PcBackTalkFrameworkOverlay`, the microG screen reader shortcut) are switched by
`/system_ext/overlay/config/config.xml`. The overlays are `system_ext_specific`: a config only governs the overlays
of its own partition (an overlay in another one, product by default for a `runtime_resource_overlay`, stays off and
mutable, which left BackTalk, PcViewer as the image editor and the quick viewer off). The build installs
`editions/overlay-config.xml` (PcViewer and BackTalk on); the Google apps edition puts
`editions/overlay-config-google.xml` in its place (`EDITION_FILES` in `addons/make_addon.py`), which turns Google's
Viewer on. A partition with a config turns off every overlay it does not list, static ones too: the config lists
Lineage's static `android.overlay.lineage` (the only other overlay in `/system_ext/overlay`) and must list any
overlay added there later. Every overlay a config names must be in the same partition, or zygote stops the boot.
The two DocumentsUI overlays name DocumentsUI's overlayable in their manifest (`android:targetName="DocumentsUICustomization"`):
without it idmap2 maps none of the resources and the overlay stays in `STATE_NO_IDMAP`, enabled but doing nothing. A
`system_ext` overlay satisfies the `system` policy of that overlayable, so no change to DocumentsUI is needed.
Launcher3's default workspaces have the
clock widget twice in the same place, Google's Clock and AOSP's: only the installed one is added.

**Default desktop (#195).** `default_workspace_desktop.xml` also lays out a new desktop: two columns at the top
left (store, browser, Files, Settings, Gallery, Calendar), the clock and date widget at the top right and the
Trash at the bottom right. Each entry is resolved on the device, so the one file serves both editions: the
Play Store or F-Droid, Chrome or our Chromium, Photos or our Gallery, Google's Clock or AOSP's. It is read only
when a desktop is created (a new user or after a reset); a desktop that exists is never touched. No weather or
search bar widget ships in either edition, so those two are not part of it.

`DIR` holds `product/` and `system_ext/` of an Android 17 x86_64 Google image you own. Google's apps
may not be redistributed: keep that zip to yourself.

**Chrome's native services (#196).** Chrome 150 declares isolated services with `android:nativeService`
(`NativeOnlySandboxedProcessService0/1`) that Android 17 starts in the native zygote (`zygote_next`, which
turns `persist.zygote.zygote_next.start_on_boot` on by itself at the first use). On these systems the
renderers exited at once and the browser closed after about 5 seconds. Refusing those services is no way
out: Chromium has no fallback for a native service that does not start, so no renderer comes up and no page
draws (#167). They run in the native zygote again by default.

The native zygote loads the service library with the host linker and has no native bridge, so an app whose
code is ARM only (Titanium, Edge from an ARM split: Chromium 159) cannot start its renderers there (#505).
For such an app (`ro.dalvik.vm.isa.<isa>` is set for its ABI) `ServiceRecord` keeps the service out of the
native zygote and ActivityManager starts it in a regular isolated process from the managed app zygote.
`ActivityThread` then runs `com.android.internal.os.NativeServiceHost` in place of the missing Java class: it
loads the library (`PROPERTY_NATIVE_SERVICE_LIBRARY_NAME`, passed in `ServiceInfo.metaData`) through the
app's class loader namespace, which goes through the native bridge, calls the entry point
(`PROPERTY_NATIVE_SERVICE_FUNCTION_NAME`) through a `NativeBridgeGetTrampoline2` trampoline
(`@CriticalNative` style, no JNIEnv) and forwards onBind, onUnbind, onRebind, onTrimMemory and onDestroy to
the `ANativeService` callbacks. The translator's own libandroid wraps those callbacks for the host already;
a raw ARM address still gets a trampoline. `persist.pc.native_services=false` runs every app's native
services this way. If an older build is stuck: `setprop persist.zygote.zygote_next.start_on_boot false` and
reboot.

### Play Store and the headless system user

- **Play Store and the headless system user**: the Play Store stays installed in user 0. The Play Store of the
  person's user starts its installs through a service of user 0's Play Store (`MultiUserCoordinatorService`);
  20261204-1506 took it out of user 0 (#123) and every install stayed pending (#138). `pc-headless-apps.sh`
  (init.pc.rc, at boot) puts it back on installs where it is missing; when the install is on a hard disk it
  waits until someone has signed in, so user 0's package broadcasts do not compete with the login screen (#229).

</details>

## ARM apps

Official builds translate ARM-only apps automatically:

| Architecture | Translator | Notes |
|---|---|---|
| `arm64-v8a` | Google `libndk_translation` (Berberis, `two-gear` mode) | Local-only vendor folder; includes 6 stability byte-patches (`ndk-translation-fixes/`) |
| `armeabi-v7a` / `armeabi` | Intel Houdini 14 | Local-only vendor folder |

- **Faster ARM translation** (**Settings > System**, off by default, `persist.sys.pc.arm.inter_region_abi`): enables Berberis's `opt-inter-region-abi` flag from the next reboot.
- **Install old apps** (**Settings > System**, off by default, `pc_allow_old_apps`): allows installing apps targeting SDK < 24 and loading 32-bit ARM libraries with `TEXTREL`.

<details>
<summary>Technical details (Berberis, Houdini 14, CPU list, <code>MAP_32BIT</code>, byte patches & <code>TEXTREL</code>)</summary>

Apps that only ship ARM code run through Google's libndk_translation native bridge (Berberis; arm64 only:
Android 17 is 64-bit). It is proprietary, so it is not in the tree: `device.mk` inherits
`vendor/pc-ndk-local/ndk_translation.mk` only when that local-only folder exists, and the builder makes it
from the Android 17 emulator image (`system-images;android-37.0;google_apis;x86_64`). A local
`vendor/gbos-local/BoardConfigLocal.mk` (also optional, included by `BoardConfig.mk`) sets
`TARGET_NATIVE_BRIDGE_ABI := arm64-v8a` when the translation is there, which adds `arm64-v8a` after `x86_64`
in the `ro.product.cpu.abilist*` properties. ARM executables run through binfmt_misc
(`CONFIG_BINFMT_MISC=y`). Never publish these folders.

**32-bit ARM apps** (`armeabi-v7a`, `armeabi`) run through Intel Houdini 14 (`14.0.0_y.GoogleGame_com1.3`, the
build of Google Play Games for PC), taken from the `14.0` folder of
[SGNight/Arm-NativeBridge](https://github.com/SGNight/Arm-NativeBridge) (commit `01df305`), which took it from
supremegamers' `vendor_intel_proprietary_houdini` (`hpe-14`). Only its 32-bit half is used; arm64 stays on
libndk_translation. The local `vendor/pc-ndk-local/houdini/houdini.mk`, included by `ndk_translation.mk`,
installs the stock `libhoudini.so` as `/system/lib/libndk_translation.so` (one bridge name serves both
zygotes), its guest libraries in `/system/lib/arm`, and its runner as the interpreter of the `arm_exe`/`arm_dyn`
binfmt_misc handlers; it sets `ro.dalvik.vm.isa.arm=x86` and `ndk_translation.mk` adds `armeabi-v7a,armeabi`
after the native ABIs. Houdini dlopens its x86 helper `/system/lib/arm/libtcb.so` by full path, so
`patches/system/linkerconfig` permits `/system/${LIB}/arm` in the system namespace (the same source builds
the `linkerconfig` of the runtime APEX that init runs). The build stops when a Houdini file is missing, so
an image never announces the 32-bit ARM ABIs without the bridge behind them. Houdini is Intel's proprietary
binary; its source repository ships it without a license file or redistribution terms, so it is never put in
git and stays in the local-only folder, like libndk_translation.

**ARM libraries are always extracted** (#586). `NativeLibraryHelper` in frameworks/base extracts the libraries
of an app installed for a translated ABI (one where `ro.dalvik.vm.isa.<isa>` is set) into `nativeLibraryDir`, even
when the app ships `extractNativeLibs=false`. Loaders bundled in apps, like the SoLoader of older React Native
releases, look inside the APK under the first entry of `Build.SUPPORTED_ABIS` (`x86_64`) and missed the ARM
libraries (Galactic Empire: `couldn't find DSO to load: libreactnative.so`). Native ABIs still load from the APK.
It applies when the app is installed or updated.

**The CPU list ARM apps see** (#402). Both translators answer `/proc/cpuinfo` with a fixed file:
`/system/etc/berberis/cpuinfo.arm64.txt` (2 CPUs) for arm64 and Houdini's `/system/lib/arm/cpuinfo` (4 CPUs) for
32-bit ARM. `/sys/devices/system/cpu` is not translated, so apps see every real CPU there. The cpuinfo library that
TensorFlow Lite, LiteRT and XNNPack use reads both, and when CPUs in sysfs are missing from `/proc/cpuinfo` it counts
no L2 cache and then writes one: TikTok crashed with a NULL write in `cpuinfo_arm_linux_init` a few seconds after
start. `rootdir/pc-arm-cpuinfo.sh` (domain `pc_arm_cpuinfo`, `sepolicy/private`) writes both files again at
`post-fs-data` into `/dev/pc-arm-cpuinfo`, with the CPUs of `/sys/devices/system/cpu/present`, each entry a copy of
the file's first one with its CPU number, and the file's header and footer kept; `pc-arm-cpuinfo.rc` then binds them
over the originals, before zygote starts. Both are installed only when `vendor/pc-ndk-local` is there. To check on
a running system: `adb shell grep -c ^processor /system/etc/berberis/cpuinfo.arm64.txt` gives the PC's CPU count.

**Translation mode** (#119, #601, #505). The arm64 translator runs in its default `two-gear` mode: code is
translated quickly on its first run and optimized again once it is hot. `init.pc.rc` no longer sets
`berberis.mode=heavy-optimize`, which optimized every piece of code before its first run: Chromium based
browsers (Quetta, Titanium) spent over 5 s at a time in `HeavyOptimizeRegion` on their main thread and were
reported as not responding. The translator maps all of its code with `MAP_32BIT`, which the kernel kept in the
1 GB between 1 GB and 2 GB, and the two copies of hot code filled it in Call of Duty Mobile (#119,
`mmap_posix.cc:128: CHECK failed`). `kernel/patches/0103` starts that window at 256 MB, so the translator gets
1.75 GB and its code still lands below 2 GB. To try another mode until the next restart:
`su -c 'setprop berberis.mode heavy-optimize'` and restart the app (an unknown mode name aborts every ARM app).

**Optimized inter-region ABI** (#700, off by default). The arm64 translator can keep the guest's `X0`, `X1`,
`X8`, `X19`, `LR` and `SP` in host registers when translated code jumps from one region to another; by default
they go through the thread state at every such jump. Google ships it off (`ro.berberis.flags=opt-inter-region-abi`),
so it stays an opt-in until it proves stable in games. Settings > System > **Faster ARM translation** (below Install
old apps, only where the image has the arm64 translator) sets it, or:

```
adb root
adb shell setprop persist.sys.pc.arm.inter_region_abi true
```

and restart the PC. `false` turns it off again, also from the next start on. The translator reads its flags
once, when zygote loads it, so `pc-arm-cpuinfo.rc` sets `ro.berberis.flags` at `load-bpf-programs`, after init
loaded the persist properties and before zygote starts (SELinux type `pc_arm_settings_prop`, which Settings may
set). `adb shell getprop ro.berberis.flags` shows `opt-inter-region-abi` when it is on. If a build.prop ever sets
`ro.berberis.flags` again, that line has to carry both flags, since a read-only property is set only once.

**Fixes to libndk_translation 37.2 r08** (`ndk-translation-fixes/`). The folder holds byte patches for six
bugs in the translator. The first two crashed WordCraft at start, the third aborted Where Winds Meet after
hours of play (#526), the fourth sent arm64 seccomp filters (Chromium's renderer sandbox) to the host kernel (#601),
the fifth killed every renderer of arm64 Chromium browsers such as Vivaldi, Edge and Quetta (#601, #505), the
sixth froze Quetta's browser process with a blank page (#601):

1. The JNI and proxy trampolines leave the old `JNIEnv*` in the high bits of `x0` after a `jboolean`, `jbyte`,
   `jchar` or `jshort` result. Rust's `jni` crate then panics with `Expected an exception after ExceptionCheck`.
2. The heavy optimizer folds a 32-bit `lsr`/`ubfx` of a constant without truncating the constant first.
   `mov x9, #0xffffffff00000000; lsr w0, w9, #5` gives `0xf8000000`.
3. A child made by arm64 `vfork()` (`popen`, `posix_spawn`) stays in the guest thread table after its `execve`.
   When the kernel reuses its pid for a new thread of the app, the app aborts with
   `guest_thread_map.cc:48: CHECK failed: result.second`.
4. Guest `seccomp()` and `prctl(PR_SET_SECCOMP)` reach the host with the guest's arm64 BPF filter, which kills
   the process on x86_64. Both now fail with `EINVAL`, like a kernel without seccomp, so Chromium's renderer
   runs without seccomp-bpf instead of trapping on every syscall.
5. The translator wraps the host JNI function table only once per process. An app zygote wraps zygote's
   `JNI<true>` table in its preload, and the renderers it forks move to `JNI<false>`, so their first JNI call
   (`NewStringUTF`) dies in `HandleNoExec`. It now wraps again whenever the table changes.
6. A guest `fork()` is a raw clone syscall, so the child inherits the translator's locks as they were. A code
   pool lock held by another thread stays locked in the child, its first translation waits forever, and a
   parent that waits for the child hangs too (Quetta's browser forks from its IO thread and waits). The
   fork now runs with the thread table, translation cache and code pool locks held, and both sides release
   them right after.

`python3 ndk-translation-fixes/apply_ndk_fixes.py vendor/pc-ndk-local` patches the local folder:

- it only acts on the original 37.2 r08 files and does nothing when they are already patched;
- a library patched by an older table is patched again from its kept original;
- it keeps the originals as `<library>.orig-37.2r08` outside `system/`.

Its README lists every patched offset with its old and new bytes.

**Old apps** that target an SDK below 24 install only after the user turns on **Settings > System > Install
old apps** (off by default). The switch writes `Settings.Global` `pc_allow_old_apps` (Settings `pc`,
`PcAllowOldAppsPreferenceController` in `BootLogPreferenceController.kt`), and the package manager (`InstallPackageHelper`, frameworks/base `pc`)
reads it at each install and then skips the low target SDK block, as
`adb install --bypass-low-target-sdk-block` does. It stays off by default because Android blocks those apps
on purpose: they escape the newer permission and privacy rules. Some old 32-bit ARM apps are only available
that way: the Eloquence TTS engine (targetSdk 19) failed with `INSTALL_FAILED_DEPRECATED_SDK_VERSION` (#208).
From adb: `adb shell settings put global pc_allow_old_apps 1`.

The same switch lets **32-bit ARM libraries with text relocations** (`TEXTREL`) load. Houdini's ARM linker
asks the host linker for the app's target SDK and refuses them from 23 on (`has text relocations`), which
stopped a copy of Eloquence repackaged to targetSdk 30. With the switch on, `ProcessList` (frameworks/base
`pc`) gives each 32-bit ARM app that targets 23 or later the `Zygote.ALLOW_TEXT_RELOCATIONS` runtime flag
(logged as `ARM libraries with text relocations allowed`); the zygote child then tells the linker target
SDK 22 (`android_set_application_target_sdk_version`) before the native bridge starts and again after
`RuntimeInit` sets the real target. ART keeps the app's real target SDK, so hidden API and compatibility
rules do not change, and x86, x86_64 and arm64 processes never get the flag. The setting is read when the
app starts: force stop a running app after turning it on. Under an enforcing SELinux policy an app that
targets 29 or later has no `execmod`, which text relocations may need; the policy is permissive for now.

</details>

## Mobile mode: device profiles (Settings > System > Device for Play Store)

Make selected apps (or all user-installed apps) see a phone, tablet or x86_64 Googlebook instead of a PC:

- **Modes:** **Selected apps** (opt-in per app) or **All apps** (all user apps except your exclusions; system apps and Play Store always stay PC so desktop Chrome/apps remain available).
- **ARM processor & Phone GPU spoofing:** optionally expose an ARM SoC, `/proc/cpuinfo`, `uname -m` (`aarch64`), hidden translator properties and a mobile GPU (default Snapdragon 8 Gen 2 / Adreno 740, or Galaxy S25 Ultra / Adreno 830) per app.
- **Editable fields:** inspect or customize individual profile fields (brand, model, fingerprint, security patch, etc.) with validation and one-click Reset.

<details>
<summary>Technical details (profiles, native props, UTS namespace, GPU overrides & validation)</summary>

Per app, the Play Store, Play Services, the Services Framework and the apps the person marks see another device: a
phone, a tablet or a Googlebook. The system and the other apps keep seeing this PC. The code is in `frameworks/base`
(`docs/pc-mobile-mode.md` there has the keys, the native property overlay and the SELinux mask).

- **Apps: Selected apps / All apps.** "Selected apps" is the list above. "All apps" is a system-wide phone mode: every
  app that is not a system app sees the device, except the ones on "Apps that keep seeing this PC" (the person adds
  and removes them, for example Chrome to keep the desktop Chrome). In that mode the system apps (desktop, Launcher3,
  SystemUI, Settings, our Pc apps) and the Play Store, Play services/microG and the Services Framework always keep this
  PC, so the Play Store still offers the desktop apps. Launchers the person installed are added to the exclusions when
  "All apps" is turned on. Changing the mode, the device or the switch in "All apps" closes no app: each app changes
  the next time it starts (`pc_device_profile_all_apps`, `pc_device_profile_excluded`).

- **ARM processor** (#455, #636): the apps on "Apps that see an ARM processor" see an ARM phone: the ABI lists of
  `Build` and `ro.*.cpu.abi*`, the SoC (`Build.SOC_MANUFACTURER`, `SOC_MODEL`, `BOARD`, `ro.soc.*`,
  `ro.board.platform`) and, through the zygote, the ARM translators' CPU list as `/proc/cpuinfo` (the files
  `pc-arm-cpuinfo.sh` writes). With "All apps", the switch `pc_device_profile_arm_abi_all` (off by default) gives it
  to every app that gets the device. The Play packages never get it.
- **Phone GPU** (#636): the apps on `pc_device_profile_gpu_packages` (or every app that gets the device with "All
  apps" and `pc_device_profile_gpu_all`, both off by default) see a phone GPU: GL vendor, renderer and version text,
  Vulkan vendor and device IDs, device name and driver, and ANGLE's GL strings. The framework sets them in that app's
  own process environment; Mesa (`external/mesa3d`, `MESA_VK_*_OVERRIDE`, `MESA_GL_VERSION_INFO_OVERRIDE`) and ANGLE
  read them. The default is an Adreno 740 and the SoC a Snapdragon 8 Gen 2; a profile can set its own with the
  `GPU.*` and `SoC.*` keys. Details in `frameworks/base` `docs/pc-mobile-mode.md`.
- **Adding to the ARM or phone GPU list** (#561): "Add app" under either list offers every app that can get the
  device in the current mode (any app with "Selected apps", the apps the person installed with "All apps"; never the
  Play packages). Both options only apply to an app that gets the device, so picking one that does not gives it the
  device first: with "Selected apps" it joins that list, with "All apps" it leaves the exclusions. Before, the
  picker offered only the apps that already got the device, with "Selected apps" just the selected list
  (`packages/apps/Settings`, `MobileModeFragment.kt`).
- **ARM phone without emulator traces** (#653, same list and switch as the ARM processor, nothing new to turn on):
  the ABI lists and SoC now also reach native code (`__system_property_get`, `getprop`, ARM code) through a second
  property file the zygote uses for these apps (`/data/system/pc-mobile-mode/<user>.arm.props`). The translator's
  properties are hidden (`ro.dalvik.vm.native.bridge` reads `0`, `ro.enable.native.bridge.exec` and
  `ro.berberis.version` are absent, as are `ro.kernel.qemu` and `ro.boot.qemu`), `ro.boot.hardware` is the profile's
  hardware and `ro.build.characteristics` says `default` instead of `desktop`. `uname -m` says `aarch64`: the zygote
  gives the app its own UTS namespace and writes `/proc/sys/kernel/arch`, which kernel patch
  `0104-uts-kernel.arch-writable-in-a-UTS-namespace-of-its-own` allows only outside the initial namespace. The Galaxy
  S25 Ultra profile carries its own SoC (SM8750, `sun`) and GPU (Adreno 830), so profile + ARM processor + phone GPU
  name one phone. Still visible: `/proc/self/maps` (translator libraries), `ro.hardware.egl=mesa`, the PC's sensors
  and battery, the GL/Vulkan extension lists, `getauxval(AT_HWCAP)`.
- The profiles are files in `/product/etc/pc-device-profiles/*.properties`, one module each
  (`pc-device-profile-<id>`, listed in `device.mk`; the sources are `frameworks/base/data/pc-device-profiles`). A new
  profile is a new file, a new `prebuilt_etc` there and a new line in `device.mk`.
- 19 come from the [Aurora Store](https://gitlab.com/AuroraOSS/gplayapi) device list (GPL-3.0-or-later; only the device identifiers, rewritten in our format), 3 from the LineageOS device trees (Pixel 9a, Pixel Tablet, partial Galaxy
  S25) and 3 are Googlebooks. Each file says where its values come from and what is not confirmed.
- A desktop (Googlebook) profile must be an x86_64 Googlebook. The HP Googlebook 14 and the Dell XPS Googlebook are ARM
  machines and were removed (#450): with their identity the Play Store installed the arm64 Google Play services, which
  then ran under the ARM translator, loaded Google's x86_64 modules next to its ARM code and crashed every few seconds.
  A person who had one of them chosen is back on "This PC".
- "This PC" (no profile) and a Googlebook profile keep `type.pc` and add `com.google.desktop.gms`, so the Play offers the
  desktop Chrome; a phone profile hides the PC features.
- **Device details** (#511): under the device list, every field the chosen profile sets (brand, manufacturer, model,
  device, product, fingerprint, build ID, hardware, bootloader, security patch) can be edited one by one. A value is
  checked before it is saved: not empty, 91 characters at most, no spaces in brand, device, product, build ID,
  hardware and bootloader, printable ASCII in manufacturer and model, the fingerprint in its
  `brand/product/device:release/id/incremental:type/tags` format and the security patch a real date. A refused value
  is not written and the previous values stay. Reset brings back the shipped profile exactly, and choosing another
  device drops the edits. Only the fields that differ are stored (`pc_device_profile_edits`); a person who never edits
  gets the shipped profile unchanged. The rules are in `frameworks/base` `DeviceProfileEdit`.
- `pc-mobile-mode-selinux-enforce` is the one-byte file the zygote mounts over `/sys/fs/selinux/enforce` for a marked
  app.

</details>

## Games

**Games** ([PcGames](https://github.com/mateusseiboth/android_packages_apps_PcGames)) is the full-screen hub for the Android and Linux games. Details
are in its README.

- **Performance overlay** (off by default, switched on in the hub): FPS, CPU and GPU use, temperatures, power and
  memory in a corner over the game (PcGames' README, "The performance overlay").
- **Instant replay** keeps the last minutes of the screen and the sound; graphics cards without a video encoder can use
  a software encoder, as an option (#669).
- **Key Mapper** ([PcKeyMapper](https://github.com/mateusseiboth/android_packages_apps_PcKeyMapper)): each mouse move is sent with the time it
  happened, so aiming is even, with an aim update interval of 0 to 20 ms (#695), a switch per game that keeps the aim
  finger inside the game window, and buttons that can be half the old smallest size (#673).
- ARM games: see [ARM apps](#arm-apps) for the faster translation switch, and [Mobile mode](#mobile-mode-device-profiles-settings--system--device-for-play-store)
  for showing an ARM phone (processor and GPU) to the apps chosen.

## Default browser

Official images ship **Chromium Android Desktop** (`org.chromium.chrome`) with a desktop tab strip, extension support and PWA installation (**Install app**). Builds without the fetched APK or signing key fall back to LineageOS's **Jelly**.

- Trade-offs vs. Jelly: gains full Chromium + extensions + WebRTC; no automatic updates between OS releases and no Google account sync.

<details>
<summary>Builder details (<code>fetch_chromium.sh</code>, signing keys & <code>WebAppService</code>)</summary>

The default browser is Chromium's **Android Desktop** build (`org.chromium.chrome`, desktop UI with a tab
strip and extensions), from the Chromium project's snapshots
(`chromium-browser-snapshots/AndroidDesktop_x64`). It replaces LineageOS's Jelly. Google's APK is never in
git: `browser/fetch_chromium.sh` downloads one pinned snapshot (number, size and sha256 in the script),
checks it, and puts `Chromium.apk` and a generated `Android.bp` in the local `vendor/pc-chromium-local`
(outside every repository). `browser/chromium.mk` (inherited by `device.mk`) adds the module `PcChromium`,
an `android_app_import` in the `product` partition that `overrides` Jelly. Credits and licenses:
[browser/NOTICE.md](https://github.com/mateusseiboth/android_device_pc_x86_64/blob/lineage-24.0/browser/NOTICE.md); the browser lists its third party code at `chrome://credits`.

```sh
export PC_CHROMIUM_CERT=$HOME/keys/pc-chromium     # path without extension: .x509.pem and .pk8
device/pc/pc_x86_64/browser/fetch_chromium.sh      # idempotent; offline once Chromium.apk is verified
```

**The signing key.** Chromium's own APK is signed with Chromium's public debug key, and the build's
test-keys are public too: anyone could sign an "update" of a browser signed with either. So the build
re-signs the APK with a dedicated key of ours. Make it once, outside the source tree and outside git:

```sh
mkdir -p ~/keys && development/tools/make_key ~/keys/pc-chromium '/CN=LineageOS for PCs Chromium/'
# an empty password, so the build can read pc-chromium.pk8 (Soong cannot ask for one)
```

Keep a backup of both files (`.pk8` and `.x509.pem`) somewhere safe and never put them in git. Lose the
key and no installed browser can ever be updated again: Android refuses an update signed by another key.
Without the pair the script removes the module and the build says "Chromium left out" and keeps Jelly; it
never signs with test-keys. Only the signature changes; the APK's content stays as Google built it.

Facts for builders: the APK is about 427 MB (`libchrome.so` alone is 282 MB, stored uncompressed as the
manifest asks), so the system image, the ISO and the update grow by that much. Only `x86_64`. The default
browser role needs no overlay: the browser role's fallback holder is the only browser in the system
(`BrowserRoleBehavior`), and the taskbar pins the browser by intent category (`default_workspace_desktop.xml`).
The desktop UI needs `android.hardware.type.pc`, which this device declares. WebView is unchanged.

What people lose and gain compared with Jelly: no automatic browser updates between our system versions
(security fixes come with our updates), no Google account sign-in or sync (Chromium has no Google API
keys), a larger image. They gain a full Chromium engine with extensions, WebRTC and a desktop interface.
DRM video goes through the system's MediaDrm, so it works only on builds that have Widevine (the
local-only `vendor/gbos-local`); H.264/AAC go through the system's MediaCodec.

**Web apps (PWA).** Chromium installs a PWA ("Install app" in the menu) through Android's own web app
installer, the `com.android.webapp` module (`WebAppService`), because the Google server that makes WebAPKs
is only open to Chrome. The installer makes a small app for the site: its own icon and name in the launcher
and the taskbar, and its own window and task. It stays off until `enable_webapp_minter` is 1, so the settings
database sets it to 1 on first boot and on update (`SettingsProvider`, version 238). Developer options >
"Enable Web App Installer Service" turns it off again, and a value the user chose is kept. With it off, Chromium
cannot install the PWA and only offers a shortcut that opens the site in a browser tab.

</details>

## Screen reader and speech engine

- **microG edition:** ships **BackTalk** (`fyi.quin.backtalk`) + **eSpeak NG** natively on `x86_64`.
- **Google apps edition:** uses **TalkBack** and Google's speech engine instead.
- **`Ctrl+Alt+Z`:** starts the screen reader anywhere — including the login and lock screens (no confirmation dialog required); a **Screen reader** button is also on the login screen.
- **`Ctrl+Alt+Shift+L`:** saves diagnostic logs to Downloads and any connected USB drive with audio beep feedback (for blind users if speech stops).
- **Startup sound:** plays a chime at the login screen automatically when spoken accessibility is enabled (override via `pc_startup_sound`).

<details>
<summary>Technical details (voice data unpacking, overlays, startup sound & build fetching)</summary>

The microG edition ships **BackTalk** (`fyi.quin.backtalk`, a TalkBack fork, Apache License 2.0,
[trypsynth/backtalk](https://github.com/trypsynth/backtalk)) as the screen reader and **eSpeak NG**
(`com.reecedunn.espeak`, GPL-3.0, [espeak-ng](https://github.com/espeak-ng/espeak-ng)) as the speech engine (#254).
Both are in `/product/app` (`PcBackTalk`, `PcEspeak`) and keep their upstream signatures. Their x86_64 code runs natively
(BackTalk and eSpeak NG both carry `x86_64`), so they need no ARM translation.

- **Ctrl+Alt+Z** starts BackTalk: `PcBackTalkFrameworkOverlay` (`editions/`) sets `config_defaultAccessibilityService` to
  `fyi.quin.backtalk/com.google.android.marvin.talkback.TalkBackService`. It is only the shortcut target: BackTalk stays
  off until the person uses the shortcut or turns it on in Settings > Accessibility. The Google apps edition hides
  BackTalk, so its `overlay-config-google.xml` turns on `PcTalkBackFrameworkOverlay` instead, with Google's
  `com.google.android.marvin.talkback/com.google.android.marvin.talkback.TalkBackService`: without a default the
  shortcut and the login and lock screens' screen reader had nothing to start.
- **Before unlocking**: Ctrl+Alt+Z also works on the login and lock screens. `AccessibilityShortcutController` treats
  `accessibility_shortcut_on_lock_screen` and `accessibility_shortcut_dialog_shown` as on when nothing is stored (stock
  Android needs the first-use warning confirmed first, so a blind person could not start the reader there). The login
  screen (`PcLogin`) has a "Screen reader" button that does the same as the shortcut. BackTalk's `TalkBackService` and
  eSpeak NG's `TtsService` are `directBootAware`, so they start before the first unlock.
- **Ctrl+Alt+Shift+L** saves the logs zip into Download, and onto any USB drive plugged in, without the screen (#540):
  a beep when it starts, a rising
  double beep when it is saved, a low buzz when it failed (`KEY_GESTURE_TYPE_PC_SAVE_LOGS` in `KeyGestureController`,
  Diagnostics' `SaveLogsActivity` and `LogSaveService`). For a person whose screen reader stopped speaking.
- eSpeak NG is the default voice: `PcPreferredApps` (`SpeechEngine`) sets `tts_default_synth` to it once per person when
  nothing was chosen (with no value Android would take the highest ranked engine, and eSpeak NG is the only one in the
  microG edition). A choice in Settings > Accessibility > Text-to-speech wins.
- eSpeak NG needs two things on disk, or it is mute (BackTalk starts and says nothing, 20261211-0956):
  - Its JNI library. Its manifest has `extractNativeLibs=true` and `android_app_import` never unpacks libraries, so the
    service died with `UnsatisfiedLinkError: libttsespeak.so not found` ("eSpeak keeps stopping"). `fetch_a11y.sh` pulls
    `lib/x86_64/libttsespeak.so` out of the APK and `a11y.mk` copies it to `/product/app/PcEspeak/lib/x86_64/`.
  - Its voice data (`espeak-ng-data`, all languages including Russian), which it unpacks from its APK into its own
    device protected storage (`/data/user_de/<user>/com.reecedunn.espeak/app_voices/espeak-ng-data`, one copy per
    user) only when its install screen (`DownloadVoiceData`) runs. Its service asks for that screen when the data is
    missing or of another version, and Android starts no activity in the headless system user: in user 0 (the login
    screen) that call threw "Cannot start activity ... for this user" and the service crashed at every boot, with no
    voice. So nothing here starts that screen. `a11y/fetch_a11y.sh` pulls the data and its version out of the APK
    (`res/t8.zip`, `res/KJ`) into `espeak-ng-data.tar` and `espeak-ng-data.version` (in `/product/etc/pc-espeak`), and
    `a11y/pc-espeak-voices.sh`, started by init at `post-fs-data` as root (`pc-espeak-voices.rc`), copies the folder
    into every user's storage that has none or has another version, with the app's owner and label, by renaming a
    finished copy into place (the version file is the last to arrive). It runs before the engine on every boot, so a
    system updated by OTA gets the data at its first boot, and it watches for a new person or a first boot's app
    folder. Nothing is remembered between runs: what is on disk decides, so clearing eSpeak NG's data in Settings is
    repaired at the next boot. Works on the live stick too. (SELinux is permissive for now: at enforcing, init needs
    a rule to write `app_data_file`, which the platform's neverallow rules allow only to the app and `installd`.)
- **Startup sound**: a short chime once the login screen is up, so a person who cannot see the screen knows the PC
  has started. `PcPreferredApps` (`StartupSoundReceiver`, `StartupSound`) plays it in user 0 at
  `LOCKED_BOOT_COMPLETED`, which Android sends after the boot animation is gone and the login screen (or, on the first
  boot, the setup wizard) is drawn. The people's users get that broadcast at sign in and are skipped. It plays once per
  kernel boot (it keeps `/proc/sys/kernel/random/boot_id` in its device protected storage), so a restart of
  system_server, SystemUI or the app repeats nothing. `Settings.Global` `pc_startup_sound` decides: unset or `-1`
  plays it when any user, the login screen's own included, has an accessibility service with spoken feedback on
  (BackTalk, TalkBack; not silent services such as the key mapper's), `1` always, `0` never. The sound is AOSP's
  `NFCSuccess.ogg` (`/product/media/audio/ui`, from `AudioPackage14`, Apache 2.0) at half level on the system
  stream, which is the media volume here (`config_single_volume`); nothing plays while that volume is muted or at
  zero. Logcat tag `PcStartupSound`. Try it with `adb shell settings put global pc_startup_sound 1` and a restart.
- The Google apps edition hides both (`GAPPS_HIDDEN` in `addons/make_addon.py`), leaves the overlay off
  (`editions/overlay-config-google.xml`) and keeps TalkBack and Google's voice from the Googlebook image (#156).
- The APKs are never in git. `a11y/fetch_a11y.sh` downloads the pinned releases (size and sha256 in the script) into the
  local `vendor/pc-a11y-local` with a generated `Android.bp`; `a11y/a11y.mk` (inherited by `device.mk`) adds the
  apps only when that folder exists. Run it before the build; it is idempotent and offline once the files verify.
  BackTalk's `dev` release is a rolling tag, so the pin must be updated when upstream replaces it.
- Notices: `a11y/NOTICE.md`. eSpeak NG is GPL-3.0: its source is at the espeak-ng link above (tag 1.52.0).

</details>
