Desktop environment, widgets, Single bar layout, display scaling and VRR, appearance options, Smart pointer, and keyboard shortcuts.

**Contents**

- [Desktop](#desktop)
- [Single bar](#single-bar)
- [Display, pointer and appearance](#display-pointer-and-appearance)
- [Wallpapers](#wallpapers)
- [Editing an app's icon and name](#editing-an-apps-icon-and-name)
- [Settings: Device category](#settings-device-category)
- [Smart pointer](#smart-pointer)
- [Alt+F4](#altf4)
- [Windows keys](#windows-keys)

---

## Desktop

LineageOS for PCs uses a desktop windowing environment by default with a taskbar, desktop icons/files, status bar, media chip, clipboard history and multi-desk support:

- **Full screen (`F11` or header layout menu):** keeps the app inside its desk; rest the pointer at the top edge for 0.5 s to reveal bars/header, or enable **Settings > System > Window buttons in full screen** (`pc_immersive_corner_buttons`) to reveal minimize/restore/close in the top-right corner.
- **Always on top:** available from the window title menu or `Win+Shift+T`.
- **Snap layouts:** hover a window's maximize button for thirds, two-thirds, and quarters.
- **Power button & Caffeine:** configure power button behavior in **Settings > System > Power**; use the **Caffeine** Quick Settings tile to keep the PC awake (unlimited / 5 / 10 / 30 min).
- **Screenshot annotation:** press `Print Screen` to draw (pen, highlighter, shapes, undo) before saving or copying.
- **Taskbar folders & desks:** enable **App folders on the taskbar** in **Settings > System > Taskbar**; enable 3- or 4-finger desk switching in **Settings > Touchpad** (or use `Ctrl+Meta+Wheel`).
- **Mouse scrolling & keyboard switcher:** built-in PC apps support mouse drag-scrolling and scrollbars; switch keyboard languages with `Ctrl+Space` / `Ctrl+Shift+Space` or the status-bar language chip.

<details>
<summary>Technical & implementation notes (Desktop, ACPI power button & WM)</summary>

On top of the base system, the desktop is made by `vendor/pc/ui` and the `pc` branches of frameworks/base
and Launcher3: a status bar with a media chip (an equalizer in the album's color and the title; a click
opens the Pulse media player, which the notifications shade shows too, not quick settings), a clipboard
history button and notification cards at the top end; a taskbar with All Apps panel; a desktop with icons,
files and apps dropped on it; the power button set in Settings > System > Power (sleep, power menu, shut down).
That choice is for the PC's own power button (ACPI, on an internal bus). A power key on a USB or Bluetooth keyboard
sleeps the PC instead of shutting it down or opening the power menu. As a general guard, a power key press less than
30 ms after the previous release of the same device is a bounce, so a burst counts as one press and never opens the
camera as a double tap (`PhoneWindowManager` and `GestureLauncherService` in our `frameworks/base`).
Some firmware sends the power button's press notification (0x80) from a wake GPE while the PC is awake: an AMD
desktop's `\_GPE._L19`, the PME of the bridge behind its USB controllers, sent three 0x80 and three 0x02 (wake)
notifications to `\_SB.PWRB` for each PME, so the ACPI Power Button reported three presses within 1 ms, and with the
power button set to shut down the PC turned itself off (#381). The kernel's ACPI button driver now reports a 0x80
50 ms later, and only when no 0x02 for the same button came in that moment; a real press sends 0x80 alone
(`kernel/patches/0057-*`, the kernel log says "status notification sent with a wake notification, not a press:
ignored").
On the Steam Deck LCD (DMI Valve Jupiter) the EC reports the power button through the AT keyboard, and the ACPI
Power Button (LNXPWRBN) reported the same press again about 40 ms after the release, so a short press slept the Deck
and opened the camera, and a long press opened the power menu and slept at once (#434). On PCs listed in
`dmi_keyboard_power_key` the ACPI power button sends no KEY_POWER; it still wakes the PC and turns the screen on
after a resume (`kernel/patches/0066-*`, the kernel log says "the keyboard reports the power button: no KEY_POWER
from ACPI"). The Steam Deck OLED (Galileo) is not listed until a log shows it has the same double report.
Settings > System > Keyboard has **Show on-screen keyboard**, which opens it even with a physical keyboard connected
(tablets with a detachable keyboard often report one that is not attached). On a tablet or detachable (SMBIOS chassis
30 and 32) it starts on (`rootdir/pc-tablet.sh`).
On a Surface Go, Go 2 or Go 3 (DMI product name) the firmware's PS/2 keyboard, which the machine does not have, is
released at boot (`rootdir/pc-tablet.sh`), so the on-screen keyboard opens by itself with the Type Cover off. On every
other PC the i8042 keyboard is left alone: it may be the real one.
With two or more keyboard languages on, the status bar shows the one in use (EN, PT, RU), next to the other
chips; Ctrl+Space and Ctrl+Shift+Space change it, and so does a click, which lists the languages with the current one
marked. In the Single bar it sits on the taskbar and the list opens above it.

A window whose app hides the system bars (a video's fullscreen button, a game, a remote desktop) fills the screen over
the bars, taskbar included (`DesktopImmersiveRequestRule`,
[#240](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/240), now without the game exception).
Full screen from the Immersive option of the header's layout menu, or F11 (the fullscreen key too), keeps every window
in its desk, also one whose app keeps its bars (a browser): the window fills the screen, the status bar and the
taskbar are hidden while it is on screen (`DesktopImmersiveBars`), and the taskbar lists the app as running when it
comes back at the bottom edge. It used to leave the desk for plain fullscreen, which dropped the header and the app from the taskbar
([#315](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/315)). The same option or F11 brings the
window back. A window capturing the keyboard keeps F11. In full screen the mouse resting at the top edge for half a
second reveals the bars and the window header (maximize button to leave, close), also with the Single bar, whose
status bar is at the bottom. The layout menu no longer shows the row of windowing mode icons under Immersive,
Maximize and Resize (`config_layoutMenuShowsWindowingPill`): they read as the icons of those options.
With System > Window buttons in full screen (`Settings.Secure` `pc_immersive_corner_buttons`, 0 when unset,
[#531](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/531)) the mouse pointer in the top right corner
of the screen shows the header of the window in full screen, minimize, restore and close included, without leaving full
screen; the header hides again when the pointer leaves it, and the bars stay hidden. Restore leaves full screen,
minimize and close act as on any window (`ImmersiveCornerReveal`, a gesture monitor only while such a window is
focused and hides the bars).
**Always on top**, in the window menu (the app name on the header) or with Win+Shift+T (the Keyboard shortcuts page
can move it, #376): the window stays above the other windows of its desk, still under the bars, the shade and popups, and
keeps it when moved, resized, minimized and restored or sent to another desk; the menu item shows a check while it is
on. Maximizing the window or taking it to full screen turns it off. WM core already keeps the always-on-top child tasks
of a desk above the others (`Task.getAdjustedChildPosition`); it now gives the focus to the window last brought to the
front under them (`Task.mPreferredTopFocusableChild`, the focus search in `DisplayContent`), and the surface of such a
window follows it to the minimization root, another desk or display (`Task.reparentSurfaceControl`).
For an app that asks for it right at launch (GameActivity or winit games), the request is reported to the desktop only
after the task's first window has drawn (`Task.fillTaskInfo`, `Task.onFirstWindowDrawn`), so the window is never
resized before its surface exists. Apps that exited in that gap now start
([#191](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/191)).

**Scrolling with the mouse in our apps.** Lists and pages of our apps (Files, Text editor, Viewer, Terminal, Disks,
Print, Network, Task manager, Diagnostics, Games, Installer, Key mapper, Remote, Root, Clipboard, Quick Share, CapivaConnect) scroll
when dragged with the primary mouse button or a touchpad click and drag, as framework lists do, and fling on release:
Compose leaves mouse drags alone (`CanDragCalculation` in foundation's `Scrollable.kt` turns dragging off for
`PointerType.Mouse`), so a mouse without a wheel could not scroll them. They also show a thin scrollbar that appears
while the content moves or the pointer moves over it and hides after a second; under the pointer it widens, its thumb
drags and a click in its track moves a page. Both come from `PcUiCompose` in `vendor/pc/ui/compose`. Where a drag
already does something it keeps doing it: Files' list and grid draw a selection rectangle or drag files, the text
editor and the text viewer select text, PDF pages select text or take the markup tools; those places get the scrollbar.
On by default (no switch: it is how framework apps already behave).

**Window layouts.** Hovering a window's maximize button opens the layout menu, which has a row of snap layouts under
Immersive, Maximize and Resize: three thirds, two thirds on the left or the right, and four quarters. A click on a tile
moves and resizes the window to that part of the screen, clear of the taskbar; the halves stay on the snap left and
right buttons (`config_layoutMenuShowsSnapLayouts`, on).
**Caffeine**: the first click on the quick settings tile keeps the PC awake with no time limit; more clicks within 5
seconds go through 5, 10 and 30 minutes and then off.
**Drawing on a screenshot**: the capture screen (Print Screen) has a second toolbar with pen, highlighter, line, arrow,
rectangle, ellipse and triangle (filled shapes hide data), eight colors, three widths and undo; the drawing goes into
the saved image and the clipboard copy, in the Selection and Screen modes. It is the owner's GNOME extension
Screenshot Draw written for SystemUI (`docs/pc-capture-draw.md` in our frameworks/base).
**Start menu and taskbar folders**: the Start menu's icons follow the icon shape and "Use themed icons in drawer", apps
in a folder can be put in another order by dragging, and with **App folders on the taskbar** (Settings > System >
Taskbar, `pc_taskbar_folders`, off by default) an app dropped on a pinned app makes a folder.
**Switching desks**: Settings > Touchpad has a three finger swipe that always switches desks and a four finger swipe
that switches desks instead of Quick Switch, both off by default; Ctrl+Meta+wheel switches desks too.

</details>

### Desktop widgets

Long-press on the desktop → **Widgets**:
- **Task Manager widgets:** CPU, memory, disk, network (24-bar graphs), battery health/time, and hardware temperatures (updated every 30 s while screen is on).
- **Weather & Agenda (`PcWidgets`):** weather via Open-Meteo (no account/API key; no network traffic until you pick a location) and 7-day calendar agenda.

<details>
<summary>Technical details (RemoteViews & update timers)</summary>

Long press on the desktop, **Widgets**: the Task Manager has CPU, memory, disk and network widgets (the value and a
bar graph of the last 24 readings, twelve minutes), battery (charge, charging or time left, health from our health
HAL) and temperatures (processor, graphics, disk, system, Wi-Fi and battery from hwmon, the hottest in the header).
**Weather and agenda** (PcWidgets) has the weather (now, today's high and low and the next three days, from
Open-Meteo, no account or key) and the agenda (the next seven days of events from the visible calendars). The weather
asks for the place when it is added, the PC's location or a city found by name, and makes no network request before
that; the agenda asks for the calendar permission when tapped. All widgets are resizable (below about 100 dp of height
they keep only the value and one line), take the wallpaper colors and follow the light or dark theme. They are
RemoteViews: Glance is in the prebuilts (1.3.0 alpha) but no app of the image uses it, and it would add WorkManager to
each app for no gain here.
Updates are kept low: the system widgets are redrawn every 30 seconds while the screen is on, from one reading for all
of them, with an inexact alarm that does not wake the PC; with the screen off nothing is read (a check every 5
minutes, and a redraw as soon as the screen comes back). Weather and agenda share a 15 minute timer of the same kind;
the forecast is downloaded again once it is an hour old, only with the screen on. Every timer stops when no widget of
its app is left. Nothing changes until a widget is placed.

</details>

## Single bar

Combine the top status bar and bottom taskbar into one bar via **Settings > System > Taskbar > Layout > Single bar**. All taskbar options live on that settings page:

| Option | Setting (`Settings.Secure`) | Default | What it does |
|---|---|---|---|
| Single bar | `pc_single_bar` | Off | Merges top status bar into the bottom taskbar |
| Classic layout | `pc_classic_bar` | Off | Windows 10 style: Start/apps on the left, nav buttons on the right (Single bar only) |
| Dock mode | `pc_bar_dock` | Off | Centered floating dock sized to its contents |
| Floating bar | `pc_bar_floating` | On | Floats Single bar / dock 6 dp above the screen edge |
| Attach when maximized | `pc_bar_attach_maximized` | Off | Slides floating bar flush to the edge while a window is maximized |
| Opaque when maximized | `pc_bar_opaque_maximized` | Off | Turns frosted bars solid while a window is maximized |
| Clock before network icon | `pc_clock_before_status` | Off | Moves the clock left of status icons (Single bar / Classic) |
| Power icon on bar | `pc_status_power_icon` | On | Shows the power icon before status icons |
| Taskbar size | `pc_taskbar_size` | `0` (Small) | `0` Small (1×), `1` Medium (1.25×), `2` Large (1.5×) |
| Separate panels | `pc_separate_shade` | Off | Opens Quick Settings and Notifications separately (for small screens) |
| Media player on bar | `pc_media_chip` | On | Shows or hides the status-bar media chip |
| Auto hide taskbar / top bar | `pc_taskbar_autohide` / `pc_top_bar_autohide` | Off | Auto-hides either bar; reveal at screen edge |
| Auto hide only when maximized | `pc_autohide_maximized_only` | Off | Auto-hides bars only while a window fills the screen |
| Top bar opacity | `pc_top_bar_opacity` | Unset | `0`–`100` opacity slider for the two-bar top bar |
| Transparency and blur | `pc_ui_blur` | On | Frosted glass blur behind bars, panels, popups and app drawer |

<details>
<summary>Full Single bar, layout, blur & SystemUI implementation notes</summary>

Settings > System > Taskbar > Layout > Single bar (`Settings.Secure` `pc_single_bar`, 0 when unset) puts the PC's
two bars in one. The top status bar goes away (its window has no top inset) and the taskbar holds everything:
the 3 navigation buttons at the left end (Launcher3's `TaskbarNavLayoutter`) and, at the right end,
SystemUI's desktop status bar contents: activity, media and keyboard language chips, notifications, clipboard, status icons
and, last, the clock and date. That is a small SystemUI window at the bottom right, as tall as
`taskbar_frame_height`, over the taskbar. The shade (notifications and quick settings) opens above its button,
centered on it and kept on the screen, like the calendar and media popups (`PcSingleBar.findPanelAnchorPx`,
#346), in the dock too. Off, nothing changes.

In the Single bar the notifications bell and the status icons are one button (as in Windows 11): a click
opens the quick settings with the notifications stacked above them in the same column above the status icons, and a
click outside or on the button closes both. The bell's unread dot shows on that button. The two bars layout keeps
the bell and the status icons apart.

More options sit on the same page, Settings > System > Taskbar:

- **Classic layout** (`pc_classic_bar`, 0 when unset, only with the Single bar): the apps button and the app icons
  start at the left edge, like Windows 10, and Back, Home and Overview go to the right end, after the status
  contents. The status window leaves `PcBarSettings.CLASSIC_NAV_RESERVE_DP` free at the right edge for them.
  With gesture navigation there are no buttons, and the apps button and icons keep their place at the left
  (the status window goes to the right edge). The start menu (All Apps panel) opens at the left, above the apps
  button, and the button has its own icon (three dots and a magnifier, `ic_taskbar_all_apps_start`, tinted with the
  theme, inside its pill with room around it). The app icons are 22 dp with Google's Material look (`PcBar.MaterialTileLook`): a round state layer under the pointer, no tile behind the focused app, and a pill under the icon in the palette's primary color, short for an open app, long for the focused one, grey when minimized. In the notification center the Clear all button works in both bar layouts: on a wide screen
  the notification stack is never made untouchable when Quick Settings opens with it. A change in the width of the status contents lays the icons out again, it does not recreate the taskbar.
- **Dock mode** (`pc_bar_dock`, 0 when unset, two bars and Single bar, not the classic layout): the taskbar floats
  6 dp above the screen edge, centered and as wide as what it holds, and grows or shrinks with every app, status
  icon or badge. In the Single bar the dock holds the apps, the status area and Back, Home and Overview at its right
  end, with a line between them; with two bars it holds the apps, then the buttons. The launcher centers the group around the status
  width SystemUI reports (`pc_status_width_px`) and says where the status area ends (`Settings.System`
  `pc_dock_status_end_px`); the status window moves there.
- **Floating bar** (`pc_bar_floating`, 1 when unset, #315): the Single bar and the docks float 6 dp above the edge. Off puts
  them on the edge with no gap (no rounded corners or shadow either). **Attach to the edge when a window is maximized**
  (`pc_bar_attach_maximized`, 0 when unset, needs the floating bar): the floating bar slides onto the edge (220 ms, the gap, the
  corners, the shadow and the side inset close) while the focused freeform window of its display is maximized, and floats
  again when none is. "Maximized" is the shell's own test, `DesktopModeUtils.isTaskMaximized` (the task's bounds equal the
  display's stable bounds): `PcBarAttachReporter` in the window decoration view model writes `Settings.System`
  `pc_bar_attached` (`_<displayId>` for other displays) on every change of the focused task. With the option on, the
  desktop's maximize bounds (`DisplayLayout`) stop above the bar alone, and the taskbar reports the height without the gap
  to the apps (`PcBar.insetsReductionPx`), so a maximized window never leaves a gap or goes under the bar. The
  status window follows the same slide. SystemUI restarts on a change of either option.
- **Opaque when a window is maximized** (`pc_bar_opaque_maximized`, 0 when unset, needs Transparency and blur, as
  in dash-to-panel): while the focused window of a display is maximized (the same `pc_bar_attached` report, which
  `PcBarAttachReporter` writes while this option or the one above is on, followed live), the frosted taskbar in any
  layout and the two bars' top bar fade to their tone at full opacity (220 ms, Launcher3's `PcBar.animateOpacity`,
  SystemUI's `rememberTopBarGlassColor`), and back when none is. The taskbar is made again on a change of the option.
- **Clock before the network icon** (`pc_clock_before_status`, 0 when unset, Single bar and Classic layout): the
  clock moves to the left of the status icons, so the status area reads clipboard, clock, network, notifications bell.
  SystemUI follows it live (`PcBarSettings.clockBeforeStatus`). Settings > System > Taskbar > Status area.
- **Power icon on the bar** (`pc_status_power_icon`, 1 when unset, #648): the power symbol before the status icons,
  in the button that opens the quick settings and their power options. Off hides it; SystemUI follows it live
  (`PcBarSettings.powerIconShown`). Settings > System > Taskbar > Status area.
- **Taskbar size** (`pc_taskbar_size`, 0 when unset, #248): 0 Small (1x), 1 Medium (1.25x), 2 Large (1.5x); the labels
  were Normal, Large and Larger before #346, the stored values did not change. Launcher3's `PcBar` scales the bar's
  height, the app tiles and icons, the Start button, the divider and the navigation buttons (`PcBarSize` holds the
  size to factor table); SystemUI's `PcBarSettings` scales the single bar's status window and its contents, and
  `DisplayLayout` the taskbar height that maximized apps stop above. The taskbar is made again on a change, SystemUI
  restarts like it does for the layout. The gap under a floating bar and the bar's side margins stay the same.
  Settings > System > Taskbar.
- **Separate panels** (`pc_separate_shade`, 0 when unset, Single bar and Classic layout): the status icons open
  the quick settings panel and the bell opens the notifications panel, each alone and highlighting only its own
  button, instead of one column of both from either button (`PcMergedShadeStartable` and the stacking in
  `OverlayShade` are off). Each panel opens above its own button. Meant for small screens, where the combined column does not fit. SystemUI restarts on a
  change, like it does for the layout. Settings > System > Taskbar.
- **Media player on the bar** (`pc_media_chip`, 1 when unset): off hides the media chip and its popup.
- **Auto hide the taskbar** (`pc_taskbar_autohide`) and **Auto hide the top bar** (`pc_top_bar_autohide`), each 0
  when unset (#313): two switches, so the top bar can stay while the taskbar hides, or the other way round. A hidden
  bar lets apps (maximized and fullscreen windows too) use its space: it provides no inset (the taskbar reports 0 to
  `TaskbarInsetsController`, the top bar provides no status bar inset) and `DisplayLayout` leaves only that bar out
  of the desktop's maximize bounds. While hidden, the bar's window is a 4 dp strip at the screen's edge: the pointer
  reaching it, or a touch on it, shows the bar over the apps, without pushing them. It hides 0.6 s after the pointer
  leaves, or 4 s after a touch, and stays while a popup, a drag or the app list is open. With the dock the bar hides
  when the pointer is on the empty sides of its row, not only when it leaves the window (`PcBar.isOverBar`). The
  Single bar and Classic layouts have no top bar: the taskbar switch hides the whole bar, SystemUI's status window
  following the taskbar through `Settings.System` `pc_bar_revealed` while it is attached, and Settings hides the top
  bar switch. The taskbar's hide button (`pc_bar_hide_button`) writes `pc_taskbar_autohide`. Both replace
  `pc_bar_autohide`: `SettingsProvider` (database version 239) copies its value to both once, and keeps it. SystemUI
  restarts when the top bar's changes; the taskbar's is followed live (`PcSingleBarTaskbarStartable`, the shell's
  `DisplayController`), since a restart showed the lock screen on every click of the hide button (#298). A user
  switch to someone with another value still restarts it. Windows already maximized follow too: when only the bottom
  of the stable bounds moves, `DesktopDisplayEventHandler` gives the new bounds to the resizable windows maximized to
  the old ones (#387). `PcBarCrashGuard` turns both off. Same screen as the layout (Settings > System > Taskbar).
- **Auto hide only for maximized windows** (`pc_autohide_maximized_only`, 0 when unset): changes what the two switches
  above do, for both bars and all displays. A bar that auto hides then hides only while a window fills the screen, and
  slides. It stays shown on an empty desktop and beside the other windows, which keep clear of it: the stable bounds
  leave its space out, and only `DisplayLayout.getMaximizeBounds` takes it. `PcBarAttachReporter` writes
  `Settings.System` `pc_window_fills_screen` (`_<displayId>` for other displays), 1 while any visible window of the
  display is maximized or covers all of it, focused or not. The taskbar and the top bar both follow it. It is written
  only while this option is on. With no bar set to auto hide the option has no effect. Same screen.
- **Top bar opacity** (`pc_top_bar_opacity`, Settings.Secure, 0 to 100, unset keeps today's look, #577): a slider
  under Transparency and blur for the top bar of the two bars layout. 0 is a clear bar with no blur, 100 is solid,
  in between the bar takes the palette tone at that opacity and is blurred only when Transparency and blur is on.
  From 50% up the bar contents follow the theme, below it they follow what is behind the bar. Opaque when a window
  is maximized still turns the bar solid, which gives the dynamic mode of Dash to Dock.
- **Transparency and blur** (`pc_ui_blur`, 1 when unset, #248): the taskbar, the top bar, the shade panels, the app
  library, the top bar's calendar and media popups and the clipboard panel (PcClipboard, #346) are frosted, a
  translucent tone of the wallpaper palette (secondary, `system_accent2_50` at 60% on the bars and 70% on the panels
  in light, `system_accent2_900` at 55% and 65% in dark) with only the screen behind each of them blurred (48 dp): a
  blur region of the window (`BackgroundBlurDrawable`), never the whole screen, and the panels stay interactive. The
  lines and pills on a frosted bar are the text color, see through; the bar contents follow the theme. Opening the
  shade no longer blurs and veils the whole screen on a PC (`isBlurredWallpaperOnShadeSupported` is false, no overlay
  scrim). Off, everything is opaque as before. It needs `ro.surface_flinger.supports_background_blur=1` (`device.mk`);
  Reduce blur effects (`disable_window_blurs`), battery saver and the thermal state pause it
  (`CrossWindowBlurListeners`). SystemUI (`PcBarSettings.glass`, `WindowRootViewBlurRepository`) and the launcher
  (`Modules.provideWindowBlurState`) follow it live; the taskbar is made again when it changes. Overview and folders
  follow the launcher's blur state too.
- **Swipe down from the top edge** (touch, #243): with the Single bar and the classic layout there is no status bar on
  top; the launcher forwards a swipe that starts at the top edge to SystemUI, which opens the notifications from
  the start side and Quick Settings from the end side (`config_invocationGestureSplitRatio`, as the two bars' status
  bar). `LauncherProxyService` moves the gesture up to the top edge and sets the expansion intent from its x.

**Look of the bars.** Frosted with Transparency and blur (above), else solid surfaces in the theme's colors (light or
dark with the system). The Single bar floats 6 dp above the bottom edge, 10 dp from the sides, 56 dp tall with 16 dp corners and a
short shadow: Back, Home and Overview in one pill at the left; the Start button (`ic_taskbar_all_apps_start`, a 22 dp
glyph on a rounded pill that takes the palette's accent container while the app list is open) and the apps at the center (30 dp icons in 46 dp buttons, the 3 buttons too, all on one center line:
an open app has a short grey mark, the focused one a tile and a long mark in the accent color); the status icons in a
pill, the time over the date and the notifications button with a count badge at the right. With two bars the top bar
is solid, its items where they were (the status icons in a pill), and the taskbar (52 dp, edge to edge) has the apps
at the center and the buttons at the right. The classic layout is 50 dp, edge to edge.

Changing the layout restarts SystemUI and recreates the taskbar (both read the setting when they start), so the
change is live after a moment. The window manager removes the desks (root tasks of the shell) with the
process. Before it ends, SystemUI moves the open windows out of the desks (`PcSingleBarRestartStartable`), and the
new shell puts them back on its desk (`DesktopTasksController.adoptParkedDesktopTasks`): the apps stay open and the
taskbar brings them up with one click. The sizes and colors live in
Launcher3's `taskbar/pc/PcBar.kt` and SystemUI's `desktop/PcBarSettings.kt` and `PcBarColors.kt`; the taskbar
reserves the bar and its gap (`DisplayLayout` uses the same height for the desktop's maximize bounds).

The notifications in that panel never fade out as the quick settings expand: in the shade's dual mode AOSP fades
them on a narrow screen, where the quick settings cover them, but on a wide screen (smallest width 600 dp or more)
both are shown at once and the fade left an empty card (#182, frameworks/base `SharedNotificationContainerViewModel`).

</details>

## Display, pointer and appearance

| Setting | Location | Options / Notes |
|---|---|---|
| Pointer style | Settings > System > Touchpad & mouse > Mouse | Black, white, tailed black, tailed white (`pc_pointer_style` `0`–`3`, shared with Linux apps) |
| System font | Settings > Display > Font | Default, Roboto, Google Sans Flex, Roboto Flex, Source Sans Pro, Noto Serif, Lato, Rubik, Comfortaa, or **Add font** (`.ttf`/`.otf`) |
| Scale | Settings > Display > Scale | Automatic, 80%, 90%, 100% (160 dpi) up to 200% (320 dpi); Linux apps stay crisp below 100% |
| Resolution | Settings > Display > Resolution | Picks from monitor modes exposed by DRM (persisted across reboots) |
| Refresh rate & AMD FreeSync | Settings > Display > Refresh rate | Sets a peak ceiling so video can drop to lower rates seamlessly on AMD panels (`freesync_video=1`) |
| Variable refresh rate (VRR) | Settings > Display (`persist.sys.pc.display.vrr`) | Enabled on VRR-capable displays at top resolution rate; turns off automatically for fixed video modes |

<details>
<summary>Technical details (Pointer, FontManager, Scale, AMD FreeSync & VRR)</summary>

**Pointer style and the Trash icon** (#165). Settings > System > Touchpad & mouse > Mouse > **Pointer style**
(`Settings.Secure` `pc_pointer_style`, 0 when unset): 0 default (black), 1 default white, 2 with tail (the arrow
with a tail, as on Googlebook), 3 with tail white. It is the framework's vector pointer set
(`enable_vector_cursor_a11y_settings`, on in this tree): `InputSettingsObserver` hands the value to
`PointerIconCache`, which loads the pointers with the white colors (`PointerIconVectorStylePcWhite`: white fill,
black outline, only while the accessibility fill and stroke colors are the defaults, so the colors the person
chose there still win) and the arrow of `pointer_arrow_tailed_vector_icon` (`VectorPointerTailed`; the hand, text,
resize and the other pointers keep their shapes and take the white colors), then asks the input reader to reload
them: the change is live. Linux apps of the Terminal show the same pointer: PcWayland offers `wp_cursor_shape_v1`
and shows Android's pointer of the shape the app asks for (GTK 4 and Qt 6 use it); an app that draws its own
cursor image (GTK 3 and older) still shows that image. The desktop's Trash icon (the Files app's `ic_trash`) is a
light gray symbolic trash can with no background, like the minimal folder icons.

Settings > System > Status bar (LineageParts) hides the options the desktop bars ignore: clock position, the
clock's auto hide, quick pulldown, the brightness slider's show and position, and the network traffic position
(`patches/packages/apps/LineageParts`).

**System font.** Settings > Display > **Font** sets the font of the system UI and the apps: Default (Roboto in
apps, Google Sans Flex in the bars), Roboto, Google Sans Flex, Roboto Flex, Source Sans Pro, Noto Serif, Lato,
Rubik and Comfortaa (OFL; Lato and Rubik come from `external/google-fonts`, Comfortaa is `fonts/Comfortaa-VariableFont_wght.ttf`, both added by `device.mk`), or **Add font**, a TTF or
OTF file the person picks. It goes through the platform's updatable fonts (`FontManager.updateFontFamily`): the
chosen family replaces the named families `sans-serif` (the apps' default) and `google-sans*` / `variable-*`
(SystemUI's text). A variable font gets weights 100 to 900, and italics from its `ital` or `slnt` axis; a static
file is one style and the others are synthesized. Our frameworks/base `FontManagerService` takes font files
without a signature from the system uid (Settings) only, lets a named family point at a preinstalled font by
PostScript name, and drops a family's update for the PostScript name `pc.reset-named-family` (Default). Files not
in the system's font map (Lato, Rubik, Comfortaa, added fonts) are copied to `/data/fonts`, sealed with fs-verity
when `/data` has it (the installer's `data.img` does). A `userdata/` folder on ext4 without the `verity` feature
and the live ISO (RAM) have none: the fonts of the system uid are kept there without it, and only they. New apps start with the new font;
SystemUI restarts itself (`Settings.Global` `pc_system_font`, `PcSingleBarRestartStartable`), Settings restarts
the home app, and apps already open change when they are opened again. Only an admin user changes it; it is
the device's, for every user. `adb shell cmd font clear` removes every font update (Settings keeps showing the last
choice until another one is picked).

**Scale and resolution.** Settings > Display > **Scale** sets how big the interface is, as on a desktop: Automatic,
100%, 125%, 150%, 175% or 200%. 100% is 160 dpi (what `init.pc.rc` gives a PC, or `androidboot.lcd_density=N`), each
step adds 25% (200, 240, 280 and 320 dpi). Automatic takes the step closest to the monitor's physical dpi (a 14"
1080p laptop gets 100%, a 14" 4K gets 200%). It sets the forced density of the internal display
(`DisplayDensityConfiguration`, `Settings.Secure` `pc_display_scale` remembers Automatic); "Display size & text"
still fine-tunes from there. 80% (128 dpi) and 90% (144 dpi) make a compact screen; Automatic never picks them. A density
that no choice gives (set with Display size or `wm density`) shows as a checked "Custom (N dpi)" row. Below 100%
PcWayland keeps Linux apps at one logical unit per pixel (`ClientDensity`), so they stay sharp at their 100% size (#670).
Settings > Display > **Resolution** lists every resolution the monitor offers
(the modes `drm_hwcomposer` reads from the DRM connector, one per resolution, keeping the current refresh rate) and
applies the pick with `DisplayManager.setUserPreferredDisplayMode`, kept across restarts. The row is hidden when the
screen offers one resolution. Both act on the internal (default) display. Settings holds
`MODIFY_USER_PREFERRED_DISPLAY_MODE` through its system uid.

**Refresh rate follows the content on AMD panels.** `kernel/modules.options` loads amdgpu with `freesync_video=1`:
a screen with a variable refresh range also lists the usual video rates under its top one (those of 24, 25, 30, 48,
50, 60, 72, 96 and 120 Hz inside the range), made from the top mode with a longer vertical blank, and amdgpu switches between
them without a modeset. `drm_hwcomposer` test-commits every mode of the built-in panel against the active one without
allowing a modeset (`SetConfigGroupsForActiveConfig`), and the modes that pass share its config group, so
SurfaceFlinger can lower the panel's refresh to the frame rate of what is on screen, a video for example. Without
the option no mode passed, since amdgpu needs a full modeset for any other mode, and the ROG Flow Z13's panel
stayed at 180 Hz (#351). Settings > Display > **Refresh rate** is a ceiling: the pick is the preferred mode and the peak rate, and the minimum
stays at its default, so a video can run at a lower rate and save battery (#681; it used to set the minimum too, which
held the Z13 at 180 Hz for a 30 fps video). External monitors get the extra rates in that list too, but their modes stay in groups of
their own, so they never switch by themselves.

**Variable refresh rate** (#351). On a screen that can vary its refresh (the connector's `vrr_capable`, read again at
every mode set and screen on because it comes from the EDID of what is plugged in), `drm_hwcomposer` sets the CRTC's `VRR_ENABLED`
while the mode is the fastest of its resolution: SurfaceFlinger has no rate to keep then, and the panel refreshes
when a frame is ready, down to the bottom of its range when nothing changes (48 to 180 Hz on the ROG Flow Z13). A slower
mode is one SurfaceFlinger picked for a video's frame rate, one of the `freesync_video` modes above: `VRR_ENABLED` goes
off in the same commit and the mode keeps its exact rate. The property is set only when it changes. Off for good with
`persist.sys.pc.display.vrr=false` (the switch in Settings > Display, set by Settings through
`pc_display_settings_prop`), or for a test with `setprop vendor.hwc.drm.vrr 0` (read every frame, `1` forces it on
where the screen allows it, an empty value goes back). SurfaceFlinger still sees fixed modes: the HWC3 `vrrConfig`
(frame rate categories instead of mode switches) is a later step. `VRR_ENABLED` changes only in a commit that sets a
mode or turns the screen on or off (#661); before such a commit it goes off in a commit of its own while the screen is
still lit (#486). amdgpu holds Panel Replay off while VRR is on, but in a commit that also turned the screen on or set a
mode it lost that hold: the stream was just enabled and its Replay not set up yet. The panel then ran Panel Replay
under VRR (`replay_state` 48 in `display.txt` with VRR on), stuttered at a few frames a second after a screen on, and
turning VRR off froze it (ROG Flow Z13, #681). `kernel/patches/0119` sets the hold again once the stream's Replay is set
up. With VRR on, `replay_state` and `replay_residency` stay 0. The bottom of the
range needs nothing from Android: amdgpu caps the vertical blank at the slowest rate of the range and repeats frames below it.
While VRR is on, `drm_hwcomposer` gives SurfaceFlinger vsync events at the mode's period in phase with the last one
(`VSyncWorker`), not the panel's vblanks (#681): those come at uneven times under VRR, SurfaceFlinger never fit them to
the mode and kept hardware vsync on, so the vsync thread woke at every vblank. Check: `dumpsys SurfaceFlinger` shows
`hwVsyncState=Disabled` while the screen stands still.

</details>

## Wallpapers

Styles & wallpapers lists an **Unsplash** category with 24 built-in wallpapers (`PcWallpapers`, from `vendor/pc/ui`).
Each one shows its title and "Photo by <name> on Unsplash", and the preview links to the photo's Unsplash page. The
photographers are Luca Micheli, Martin Martz and Plufow Le Studio; the photos are free to use under the
[Unsplash License](https://unsplash.com/license). Thanks to davewuk, who selected them in issue #264. The credits of
every image are in `vendor/pc/ui/wallpapers/CREDITS`. The default wallpaper is a capybara photo by haki ost from Unsplash (`vendor/pc/ui/default-wallpaper`, set through `ro.config.wallpaper`).

## Editing an app's icon and name

The menu of an app (long press or right click) has **Edit** on the desktop, All Apps, the taskbar, its app list and
search results. It opens a dialog with the app's icon and name. Tap the icon to pick another: the app's own icon, an
icon of any installed icon pack (a searchable grid, the pack's own match for the app first), or an image from the
gallery or the files (copied into the launcher's private storage and scaled to the icon size). **Reset** gives back the
original icon and name.

The choice is kept per app and user in the launcher's own preferences (`icon_overrides`, the images in its `files`
folder) and applied by `IconCache` over what it loaded, so it wins over the global icon pack (Settings, Desktop) and
shows everywhere the app does; saving or resetting refreshes the icons without a restart. If the chosen icon pack is
uninstalled, the app goes back to the global pack's icon or its own.

## Settings: Device category

The Settings home page has a **Device** entry next to Connected devices, as on the Googlebook. It is AOSP 17's
desktop Settings (`DeviceDashboardFragment`), the same code the Googlebook ships; two switches turn it on, both in
`vendor/pc/ui`:

- `flags/aconfig/cp2a/com.android.settings.flags`: the read-only flag `show_top_level_device_category`, on only
  in trunk_staging upstream. It goes with vendor/pc/ui's other Googlebook flags, not in a patch to vendor/lineage.
- `overlay/PcDesktopSettingsOverlay`: `config_show_top_level_device_category`. The flag alone changes nothing.

What Device holds and why:

| Entry | Page | Shown |
|---|---|---|
| Mouse | Mouse settings (pointer speed, buttons, scrolling, smart pointer) | while a mouse is connected |
| Touchpad | Touchpad settings | while a touchpad is connected |
| Keyboard | Keyboard settings (on-screen and physical keyboards) | always |

<details>
<summary>Implementation details (<code>DeviceDashboardFragment</code> & overlays)</summary>

| Display | Display (brightness, dark theme; every connected monitor at the top, with its resolution) | always |
| Sound | Sound | always |

- Keyboard, mouse and touchpad leave System; display and sound leave the home page. Nothing else moves.
- **Storage and Battery stay on the home page**, as on the Googlebook. The Power page (power button, lid,
  performance mode, charge limit) stays in System. Putting them in Device too would list them twice.
- **Connected monitors** move from Connected devices to the top of Display (`ExternalDisplayPreferenceController`).
  A desktop's main monitor is listed there too; a laptop's built-in panel is not (`ConnectedDisplayInjector`).
- **No dead entries.** The Googlebook's Device page also has "Light animations", Google's app for its keyboard
  lights: it is not in our tree, so the entry does not exist. Mouse and touchpad hide when none is connected, as they
  did in System.
- **Our System switches stay.** Settings uses `system_dashboard_fragment_desktop.xml` and
  `top_level_settings_expressive_desktop.xml` with this category; packages/apps/Settings
  (`feature-device-category`) adds the switches we had put in the usual System layout only (Touch-first tablet UI,
  Android title bar on Linux apps) and LineageOS's order of the home page (accounts near the end).
- Not taken from the Googlebook's Settings overlay: the Bluetooth category, search in the left pane, the PIN pad and
  the pane sizes. They are separate changes.

</details>

## Smart pointer

Off by default (**microG edition**; enable in **Mouse** or **Touchpad** settings). Shake the cursor or press `Meta+G` to freeze the screen and act on anything under it: copy/translate/search text, open links, OCR/save areas, or share files. Optionally connects to a local OpenAI-compatible server (Ollama, llama.cpp).

- On the **Google apps + Gemini** edition, Google's Magic Pointer replaces it automatically.

<details>
<summary>Technical details (<code>PcSmartPointer</code> & contextual search integration)</summary>

Off by default (microG edition). Smart pointer in the Mouse and the Touchpad settings turns it on; then shake the
pointer, or press Meta+G (or any key bound to "Contextual cursor" in the keyboard shortcuts), and the screen freezes
and dims. Click what you want, or drag over an area, and pick an action: copy, search, translate, define, share and
the text apps for text; open, copy or share a link; copy, save (Pictures/Smart pointer), share or read the text of an
image or area; open with or share the file the app in front has open. Up to 10 things at once; Esc, the same shake
or key, or a click on nothing closes it. An assistant is optional: a server with the OpenAI chat completions protocol
on the computer or the network (llama.cpp, Ollama) adds suggestions and a prompt; without one the rest works. It is
the open counterpart of the Googlebook's Magic Pointer, which needs Gemini.

SystemUI's AOSP shake detector and the Meta+G gesture (`contextualcursor/`, flag
`enable_contextual_cursor_desktop_entrypoints`, also on for PC) send a broadcast to the app in the person's user
while `pc_smart_pointer_enabled` is 1; the app asks the contextual search service (AOSP, Circle to Search's plumbing)
for the screenshot and the text of the windows on screen, and the service starts it with them because
`editions/PcSmartPointerFrameworkOverlay` names it the contextual search app. The Google apps edition leaves that
overlay off and hides the app (`addons/make_addon.py` SMART_POINTER_PATHS); its Magic Pointer is Google's, and
SystemUI opens Google's pointer first when it is installed, so one gesture never opens two pointers. With Google's
Magic Pointer installed (Gemini add-on) and `use_contextual_cursor` on, a shake opens it even with the Smart pointer
switch off. A shake over a maximized game is ignored for both pointers (as on a Googlebook); Meta+G and the status bar
chip still work there. Details: packages/apps/PcSmartPointer/README.md.

</details>

## Alt+F4

`Alt+F4` closes the focused window (never the launcher). Linux apps (`PcWayland`) receive a graceful close request first so unsaved work prompts can appear, with an 8-second "not responding" fallback.

<details>
<summary>Implementation notes (<code>AppCloseRequest</code> & <code>xdg_toplevel.close</code>)</summary>

Alt+F4 closes the focused window or app, like the close button in the window header (the same gesture as
Meta+Ctrl+W, bound in `InputGestureManager`). It works on freeform, fullscreen and split apps; the launcher is never
closed. A Linux app (PcWayland) gets a close request first, from any close (header button, Alt+F4, taskbar,
Overview): `AppCloseRequest` (frameworks/base) sends it instead of removing the task, PcWayland sends
`xdg_toplevel.close` (WM_DELETE_WINDOW for X11 through xwayland-satellite) and the window stays up until the app closes
it, so a save prompt does not make it vanish. An app silent for 8 s gets a "not responding" dialog with Close app and
Wait (Close app ends the app through pc-containerd's `kill`, or `pc-x11-kill` for an X11 app). Only system apps that declare `org.lineageos.window.PROPERTY_HANDLES_CLOSE_REQUEST` are handled this way; other
apps are removed as before. The shortcut is listed in the shortcuts helper (Meta+/).

</details>

## Windows keys

Customize almost any shortcut in **Settings > System > Keyboard > Physical keyboard > Keyboard shortcuts** (view current bindings anytime with `Win+/`):

| Shortcut | Action |
|---|---|
| `Win+V` | Toggle clipboard history panel |
| `Win+A` | Open Quick Settings |
| `Alt+F4` | Close focused window |
| `Win+Shift+T` | Toggle Always on top |
| `Meta+G` | Smart pointer / Contextual cursor |
| `Ctrl+Space` / `Ctrl+Shift+Space` | Next / previous keyboard language (rebindable, incl. `Win+Space`) |
| `Copilot` (`Meta+Shift+F23`) | Open assistant (never toggles touchpad) |
| `Win+/` | Show keyboard shortcuts viewer |

<details>
<summary>Technical details (<code>InputGestureManager</code> & <code>PcKeyboardShortcutsFragment</code>)</summary>

- **Win+V** opens or closes the clipboard history panel, like a click on the status bar's clipboard button (a PC
  key gesture, `KEY_GESTURE_TYPE_TOGGLE_CLIPBOARD_HISTORY`, handled by SystemUI's `ClipboardHistoryShortcut`, #347).
  The panel is a window of PcClipboard's history service (an application overlay, under the bars), not an
  activity: the window in front keeps the focus and its title bar stays active, as with the other bar popups. It
  takes the keyboard only once clicked, and closes on a click outside, Esc, the button or Win+V (#346).
- **Win+A** opens quick settings (#347). Both are listed in the shortcuts helper (Meta+/).
- **Copilot key** (Meta+Shift+F23): opens the assistant, or the assistant choice in Settings when no assistant app is
  set (`PhoneWindowManager`, #347). It no longer turns the built-in touchpad off (`PcTouchpadToggleController`, #345).
- **Keyboard shortcuts page** (#376): Settings > System > Keyboard > Physical keyboard > **Keyboard shortcuts**
  (`PcKeyboardShortcutsFragment`) lists every system shortcut by section (system, screenshots, windows, desktops,
  keyboard language, accessibility). Each one can get other keys (Change), a second combination (Add another), be
  turned off or go back to its default; Reset all shortcuts clears everything. Keys already used by another action ask
  before they move. Win+Space can now switch the keyboard language: give it to Next language and the assistant row
  says it moved. Defaults are unchanged.
  - Fixed and shown as such: the Copilot key (assistant, never the touchpad, #345), Alt+Tab, the Win key alone (app
    list) and Ctrl+Alt+Z. Ctrl+C/V/X/Z/Y/A stay reserved for apps.
  - Built on Android's custom input gestures, stored per user (`InputDataStore`, survives reboots and updates) and
    applied at once. A custom gesture on a default's keys takes them (`InputGestureManager`); one of type
    `KEY_GESTURE_TYPE_PC_DISABLED` turns that default off and the keys go to the app.
    `KEY_GESTURE_TYPE_LANGUAGE_SWITCH_PREVIOUS` is the previous-language action (Ctrl+Shift+Space by default).
    Ctrl+Space, Ctrl+Shift+Space, Print Screen and F11 are handled in `KeyGestureController` code and are listed and
    changeable the same way. Settings reads the defaults with `InputManager.getDefaultInputGestures`.
  - The shortcuts list (Win+/) stays a viewer: defaults whose keys the user moved or turned off are hidden there, and
    the user's keyboard language keys show under Input.

</details>
