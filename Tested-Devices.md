Community-tested laptops, tablets, 2-in-1s, virtual machines, and desktop components (motherboards, processors and graphics cards). All compatibility tables are directly searchable with `Ctrl+F`.

**Contents**

- [Tested devices](#tested-devices)
- [Tested hardware for desktops](#tested-hardware-for-desktops)

---

## Tested devices

What people reported on real PCs up to 2026-12-29, with releases up to 20261228-1403. The newest report of
each device counts.

✅ works, confirmed on that device | ⚠️ works in part, see the notes | 🔧 a fix was made, not confirmed on that
device yet (it may only be in the next ISO) | ❌ does not work | n/a the PC has none | · not reported

| Device | Boot | Display | Video | Wi-Fi | BT | Sound | Mic | Camera | Touch / pen | Keyboard / touchpad | Sensors | Suspend | Battery | Secure Boot | Issues |
|---|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|---|
| Acer Nitro (Radeon Renoir/Cezanne + NVIDIA GA104) | ✅ | ✅ | 🔧 | · | · | · | · | · | · | · | · | · | · | · | [#25](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/25) |
| Acer Aspire S5-391 | ✅ | ✅ | · | ✅ | · | · | · | · | · | · | · | · | · | · | [#33](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/33) |
| Acer Chromebook Spin 11 R751T (Celeron N3350, HD 500) | ✅ | ✅ | ✅ | · | ✅ | ✅ | ✅ | · | · | ✅ | · | · | ✅ | · | [#59](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/59), [#85](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/85), [#86](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/86), [#90](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/90), [#91](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/91), [#304](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/304), [#311](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/311), [PcLogin#1](https://github.com/mateusseiboth/android_packages_apps_PcLogin/issues/1), [PcInstaller#1](https://github.com/mateusseiboth/android_packages_apps_PcInstaller/issues/1) |
| Acer Aspire Lite AL15-41 (Ryzen 5 5625U) | · | · | ✅ | · | · | · | · | · | · | · | · | · | · | · | [#266](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/266) |
| Acer Veriton X4110G desktop (AMD A8 PRO-7600B, Radeon R7) | ✅ | · | 🔧 | · | · | · | · | · | · | · | · | · | · | · | [#429](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/429) |
| Acer TravelMate P414 (Flute_ADP, i5-1240P, Realtek ALC256, Intel AX211) | ✅ | · | · | ✅ | · | ✅ | · | 🔧 | · | · | · | · | · | · | [#691](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/691) |
| Acer Aspire Vero AV16-71P (SoundWire speakers) | ✅ | · | · | · | ✅ | ✅ | · | · | · | · | · | · | · | · | [#457](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/457) |
| Acer Aspire 3 A315-59 (Intel 12th gen) | 🔧 | · | · | · | · | · | · | · | · | · | · | · | · | · | [#498](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/498) |
| Acer Nitro V15-41 (Ryzen 7 7735HS, GeForce RTX 4050) | ✅ | · | · | · | · | · | · | · | · | · | · | · | · | · | [#590](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/590) |
| Acer Chromebook Spin 311 R721T (AMD Stoney Ridge, DA7219 + MAX98357A) | ✅ | · | · | · | · | ✅ | ✅ | · | · | · | · | · | · | · | [#604](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/604), [#671](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/671) |
| Apple MacBook Pro 7,1 (Core 2 Duo P8600) | ❌ | · | · | · | · | · | · | · | · | · | · | · | · | · | · |
| Apple MacBook 5,3 (Core 2 Duo) | ❌ | · | · | · | · | · | · | · | · | · | · | · | · | · | [#158](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/158) |
| Apple MacBook 10,1 (12" 2017, Cirrus CS4208, Apple NVMe 106b:2003) | ✅ | · | · | ⚠️ | · | ⚠️ | · | · | · | ✅ | · | ✅ | · | · | [#676](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/676), [#677](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/677), [#678](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/678) |
| Apple MacBook Air 7.2 (i7-5650U, Cirrus CS4208) | ✅ | · | · | ✅ | · | ✅ | ✅ | ✅ | · | · | · | ✅ | 🔧 | · | [#161](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/161), [#184](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/184), [#185](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/185), [#186](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/186), [#219](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/219), [#275](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/275), [#325](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/325), [#326](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/326), [#327](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/327), [#344](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/344), [#408](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/408), [#491](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/491) |
| Apple MacBook Pro 15" Late 2013 (Intel HD 4000 + NVIDIA, Broadcom BCM43602, `apple_gmux.igd=1`) | ✅ | ✅ | ✅ | ✅ | · | ✅ | · | · | · | · | · | · | · | · | [#99](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/99), [#100](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/100), [#277](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/277), [#439](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/439) |
| Apple MacBook Pro Late 2013 (4 GB) | · | · | · | · | · | · | · | · | · | · | · | ⚠️ | · | · | [#326](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/326) |
| Apple MacBook Pro 13" 2016 (A1708, Iris 540) | ❌ | · | · | · | · | · | · | · | · | · | · | · | · | · | [#432](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/432) |
| Apple MacBook Pro 11,5 (15" mid 2015, i7-4870HQ, Radeon R9 M370X) | ✅ | ✅ | ✅ | · | · | · | · | · | · | ⚠️ | · | · | · | · | [#158](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/158), [#168](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/168), [#189](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/189) |
| Apple MacBook Pro 13" 2014 and 2015 | ✅ | ✅ | · | · | · | · | · | · | · | ✅ | · | · | · | · | [#140](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/140), [#158](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/158), [#206](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/206), [#207](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/207) |
| ASUS Vivobook Go E1504FA (Ryzen 5 7520U, Radeon 610M, Intel AX210 Wi-Fi) | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | · | · | ✅ | · | ✅ | ✅ | · | [#260](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/260), [#292](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/292), [#377](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/377) |
| Asus A412DA (Ryzen 5 3500U, Radeon Vega 8, Intel Wi-Fi) | ✅ | ✅ | · | ✅ | ✅ | ✅ | · | ✅ | · | ✅ | · | ⚠️ | ✅ | · | [#307](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/307), [#334](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/334), [#339](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/339), [#355](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/355), [#412](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/412), [#420](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/420) |
| Asus X102B (AMD A4-1200, Radeon HD 8180) | ❌ | · | · | · | · | · | · | · | · | · | · | · | · | · | [#32](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/32) |
| ASUS X550CC (i3-3217U, HD 4000 + GT 720M) | ✅ | ⚠️ | ✅ | ✅ | ✅ | ⚠️ | · | ❌ | · | ✅ | · | ✅ | · | · | [#371](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/371), [#372](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/372), [#373](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/373), [#389](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/389), [#454](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/454), [#544](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/544), [#633](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/633) |
| ASUS X454Y (AMD A8-7410, Radeon R5) | ✅ | ✅ | ✅ | ✅ | ✅ | ⚠️ | ⚠️ | ⚠️ | · | ✅ | ✅ | ✅ | · | · | [#279](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/279) |
| ASUS Transformer T100TA (Bay Trail, 32-bit UEFI) | ✅ | · | · | ✅ | ✅ | ✅ | ✅ | ❌ | · | ✅ | · | · | · | · | [#288](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/288), [#350](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/350) |
| ASUS Transformer T100HAN (Cherry Trail Atom) | 🔧 | · | · | · | · | · | · | · | · | · | · | · | · | · | [#422](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/422) |
| ASUS ROG Flow Z13 2025 (GZ302EA, Ryzen AI Max+ 395) | ✅ | ⚠️ | ⚠️ | · | · | · | · | ⚠️ | · | ✅ | · | ✅ | ✅ | · | [#230](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/230), [#351](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/351), [#486](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/486), [#616](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/616), [#624](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/624), [#681](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/681), [#685](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/685) |
| ASUS Vivobook 16 X1607CA (Core Ultra 5 225H, Arrow Lake-H) | ✅ | ✅ | 🔧 | · | · | · | · | · | · | · | · | · | · | · | [#215](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/215) |
| ASUS E402NA (Celeron Apollo Lake, ELAN1200 touchpad) | ✅ | · | · | · | · | · | · | · | · | ✅ | · | ✅ | · | · | [#301](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/301) |
| ASUS Vivobook Pro 15 K6502HC (i9-11900H, Iris Xe + GeForce RTX 3050) | ✅ | · | · | · | · | 🔧 | · | · | · | ❌ | · | ⚠️ | · | · | [#552](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/552) |
| ASUS VivoMini VC65 desktop (i5-6400T, HD 530) | ✅ | · | · | · | · | · | · | · | n/a | 🔧 | n/a | · | n/a | · | [#453](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/453) |
| ASUS FX505DT (Ryzen, Radeon Vega 8 + GeForce GTX 1650) | ✅ | ✅ | · | · | · | · | · | · | · | · | · | · | · | · | [#492](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/492) |
| ASUS ROG Ally X | ✅ | · | · | · | · | · | · | · | · | · | · | · | · | · | [#644](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/644) |
| ASUS X550JF (i7-4720HQ, HD 4600 + GeForce 930M) | ✅ | ✅ | · | · | · | · | · | · | · | · | · | · | · | · | [#664](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/664) |
| Axioo Hype 5 G12 (i5-1235U) | 🔧 | · | · | · | · | · | · | · | · | · | · | · | · | · | [#496](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/496) |
| Bmax Y11 Plus (Celeron N5100, Jasper Lake, ES8336) | ✅ | ✅ | 🔧 | · | ✅ | ✅ | · | · | · | · | · | · | · | · | [#458](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/458), [#531](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/531) |
| Chuwi UBook Pro (Celeron N4100) | ✅ | ✅ | · | · | ✅ | · | · | · | ✅ | ✅ | 🔧 | 🔧 | ✅ | · | [#38](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/38), [#40](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/40), [#42](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/42), [#43](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/43), [#49](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/49), [#119](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/119), [#127](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/127), [#143](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/143), [#152](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/152), [#405](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/405), [#406](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/406), [#421](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/421) |
| Chuwi MiniBook X (Intel N150) | ✅ | ✅ | · | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | · | · | · | [#142](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/142), [#150](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/150) |
| Chuwi Hi12 (Atom x5-Z8350) | ✅ | ✅ | 🔧 | ✅ | ✅ | ✅ | · | · | ✅ | · | ⚠️ | ✅ | ✅ | · | [#328](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/328), [#614](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/614) |
| Dell Inspiron N5110 (i5-2430M, HD 3000 + GT 525M) | ⚠️ | ✅ | ⚠️ | ✅ | ✅ | ✅ | · | · | · | ⚠️ | · | ✅ | ✅ | · | [#1](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/1) |
| Dell Latitude 7490 (i7-8650U, UHD 620) | ✅ | ✅ | ✅ | · | · | ✅ | · | · | · | · | · | ⚠️ | · | · | [#3](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/3), [#4](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/4), [#5](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/5), [#286](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/286) |
| Dell Chromebook 11 3189 (Celeron, Elan touchpad, RT5650 audio) | ✅ | · | · | · | · | ✅ | ✅ | ❌ | · | 🔧 | · | · | · | · | [#394](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/394), [#395](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/395), [#396](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/396), [#397](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/397), [#431](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/431), [#433](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/433), [#547](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/547), [#548](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/548) |
| Dell Latitude 3380 (i5-7200U, UHD 620, Qualcomm QCA9377 Wi-Fi and Bluetooth) | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | n/a | ✅ | n/a | ✅ | ✅ | ✅ | [#146](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/146), [#502](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/502) |
| Dell Latitude E5250 (i7-5600U, HD 5500, Ethernet) | ✅ | ✅ | · | ✅ | ✅ | ✅ | ✅ | ✅ | · | ✅ | · | · | · | · | [#332](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/332), [#338](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/338), [#392](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/392) |
| Dell Latitude E6430 (i5 3rd gen, HD 4000, ALPS DualPoint touchpad, Broadcom BCM43228) | ✅ | · | · | ✅ | · | · | · | · | · | ✅ | · | ⚠️ | · | · | [#367](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/367), [#376](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/376), [#403](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/403), [#436](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/436), [#532](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/532), [#593](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/593), [#696](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/696) |
| Dell Vostro 3420 (i5-1235U, Iris Xe + MX550, Cirrus CS8409 audio) | ⚠️ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | · | ✅ | · | ✅ | ✅ | ✅ | [#27](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/27), [#53](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/53), [#72](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/72) |
| Dell Latitude 7420 (i5-1145G7, Iris Xe, ALC289, DW5829e Snapdragon X20 LTE) | ✅ | ✅ | · | ✅ | · | 🔧 | ✅ | ✅ | · | · | · | · | · | · | [#94](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/94), [#97](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/97), [#118](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/118), [#141](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/141), [#161](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/161), [#172](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/172), [#313](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/313), [#331](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/331) |
| Dell Latitude 7440 (DW5829e Snapdragon X20 LTE) | ✅ | · | · | · | · | · | · | · | · | · | · | · | · | · | [#94](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/94) |
| Dell XPS 15 9575 2-in-1 (i7-8705G, Radeon RX Vega M GL) | ✅ | ✅ | · | · | · | · | · | · | · | · | · | · | · | · | [#55](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/55), [#233](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/233) |
| Dell OptiPlex 3080 Micro desktop (i3-10100T, UHD 630, Intel AC 3165 Wi-Fi) | ✅ | ✅ | · | ✅ | · | · | · | · | n/a | ✅ | n/a | · | n/a | · | [#375](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/375) |
| Dell Inspiron 14 7440 2-in-1 | · | · | · | · | · | ✅ | · | · | · | · | · | · | · | · | [#139](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/139) |
| Dell Latitude 7320 Detachable (Tiger Lake, Iris Xe, SoundWire RT711 + RT1316) | ✅ | ✅ | ✅ | · | ✅ | ✅ | · | · | · | · | ✅ | · | · | · | [#147](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/147), [#162](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/162), [#174](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/174), [#175](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/175), [#255](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/255), [#267](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/267) |
| Dell Chromebook 11 3180 (Kefka, Celeron N3060, 4 GB, RT5650) | ✅ | · | · | · | ✅ | ⚠️ | 🔧 | · | · | · | · | · | · | · | [#395](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/395), [#541](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/541), [#543](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/543), [#634](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/634) |
| Dell Latitude 7410 Chromebook Enterprise (drallion360, Intel ISH sensors) | ✅ | · | · | · | · | · | · | · | · | ✅ | ✅ | · | · | · | [#448](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/448) |
| Dell Latitude 5510 | ⚠️ | · | · | · | · | · | · | · | · | · | · | · | · | · | [#46](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/46) |
| Dell Inspiron 15 3000 (Broadcom BCM43142 Wi-Fi and Bluetooth) | ✅ | · | · | ✅ | · | · | · | · | · | · | · | · | · | · | [#99](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/99) |
| Dell Precision 5550 (NVIDIA GPU) | ✅ | ✅ | · | · | · | · | · | · | · | · | · | · | · | · | [#116](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/116) |
| Dell Precision 5520 (Xeon E3-1505M v6, NVIDIA GPU) | ✅ | · | · | · | · | · | · | · | · | · | · | · | · | · | [#181](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/181) |
| Dell OptiPlex 390 desktop (i5 2nd gen, GeForce GTS 450), legacy BIOS | ⚠️ | ⚠️ | ✅ | · | · | · | · | n/a | n/a | ✅ | n/a | · | n/a | · | [#229](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/229), [#237](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/237) |
| Dell Latitude 5175 (m5-6Y57, HD 515, Wacom touch and pen, IPU3 cameras) | ✅ | ✅ | · | ✅ | ✅ | 🔧 | · | 🔧 | ✅ | ✅ | ✅ | · | ✅ | · | [#509](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/509), [#510](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/510) |
| Dell Latitude 5290 2-in-1 (IPU3 OV5670 + OV8858) | ✅ | · | · | · | · | · | ✅ | ✅ | · | · | · | · | · | · | [#517](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/517) |
| Dell Precision 3560 (i7-1165G7, Iris Xe + NVIDIA T500) | ✅ | ✅ | 🔧 | · | · | 🔧 | · | · | · | · | · | · | · | · | [#506](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/506), [#518](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/518), [#528](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/528) |
| Dell Chromebook 3110 (Cret, CS42L42 audio) | ✅ | · | · | · | · | ✅ | 🔧 | · | · | · | · | · | · | · | [#568](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/568) |
| Dell Latitude E6410 (i5-520M, NVIDIA NVS 3100M on nouveau) | ✅ | ⚠️ | · | · | · | ✅ | · | · | · | · | · | · | · | · | [#588](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/588) |
| Dell OptiPlex 7010 desktop (i5-3470, Barrot USB Bluetooth dongle) | ✅ | · | · | · | ✅ | · | · | · | n/a | · | n/a | · | n/a | · | [#459](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/459) |
| Dell Latitude E5570 (i7-6600U, HD 520 + AMD Radeon) | ✅ | ✅ | · | · | · | · | · | · | · | ⚠️ | · | · | · | · | [#606](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/606) |
| Dell Vostro 3501 (i3-1005G1) | ✅ | ✅ | · | · | · | · | · | · | · | · | · | · | · | · | [#670](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/670), [#694](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/694) |
| Exo Winart WP13 2-in-1 (Celeron N4020) | ✅ | · | · | ⚠️ | ❌ | ❌ | ❌ | · | ❌ | ⚠️ | ✅ | ⚠️ | · | · | [#291](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/291) |
| Fujitsu Arrows Tap Q739 (i5-8365U, UHD 620, Intel AC9560) | ✅ | ✅ | ✅ | ⚠️ | ✅ | · | · | · | ✅ | · | ✅ | · | · | · | [#78](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/78) |
| Fujitsu Lifebook U9311X (360-degree convertible) | ✅ | · | · | · | · | · | · | · | · | · | ❌ | · | · | · | [#414](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/414) |
| Gateway GWTC116-2 (11.6" 2-in-1, Silead touch screen) | ✅ | · | · | · | · | · | · | · | ✅ | · | ✅ | · | · | · | [PR #662](https://github.com/mateusseiboth/android_device_pc_x86_64/pull/662) |
| HP 250 G4 (Broadcom BCM43142 Wi-Fi and Bluetooth) | ✅ | · | · | ✅ | ✅ | · | · | · | · | · | · | · | · | · | [#516](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/516) |
| HP 255 15.6 G10 (Ryzen 5 7520U, Radeon 610M) | 🔧 | ✅ | · | ❌ | 🔧 | · | · | · | · | · | · | · | · | · | [#12](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/12) |
| HP 255 G7 (AMD A4-9125, Radeon R3 Stoney Ridge, Realtek RTL8821CE Wi-Fi and Bluetooth) | ✅ | ✅ | · | ⚠️ | ✅ | ❌ | ❌ | ✅ | · | ✅ | · | · | · | ✅ | [#234](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/234) |
| HP 14s (14s-cf3062tu) | ✅ | ✅ | · | · | · | · | 🔧 | 🔧 | · | ⚠️ | · | · | · | · | [PcDiagnostics#1](https://github.com/mateusseiboth/android_packages_apps_PcDiagnostics/issues/1) |
| HP 245 G8 (Ryzen 3 3300U) | ✅ | ✅ | · | · | · | · | · | · | · | ⚠️ | · | · | ✅ | · | [#410](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/410) |
| HP Chromebook x360 11 G2 EE (Celeron N4000, UHD 600) | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ❌ | ✅ | ✅ | ⚠️ | ❌ | ✅ | ✅ | · | [#84](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/84) |
| HP Pavilion x360 14-dh0 (i3-8125U, UHD 620) | ✅ | 🔧 | · | · | · | · | · | · | · | ✅ | ✅ | · | · | · | [#80](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/80), [#210](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/210), [#232](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/232), [#261](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/261), [#273](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/273), [#341](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/341), [#438](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/438), [#469](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/469), [#507](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/507) |
| HP Pavilion 15-eg1xxx (i5-1155G7, Iris Xe) | ✅ | · | · | · | · | · | · | · | ✅ | · | · | · | · | · | [#383](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/383), [#400](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/400), [#401](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/401), [#402](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/402), [#416](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/416), [#417](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/417) |
| HP ProBook 11 G2 (i3-6100U) | ✅ | · | · | · | · | · | · | · | · | · | · | · | · | · | [#419](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/419) |
| HP EliteDesk 800 G2 TWR desktop (i5-6500, HD 530, Ethernet) | ✅ | ✅ | · | · | · | ✅ | · | · | n/a | · | n/a | · | n/a | · | [#220](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/220), [#221](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/221), [#231](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/231) |
| HP ProBook 6560b (Sandy Bridge, HD 3000, Ethernet) | ✅ | ✅ | · | ✅ | ✅ | ✅ | · | ✅ | n/a | ✅ | · | · | · | · | [#356](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/356) |
| HP ENVY x360 m6 Convertible (i7-7500U, HD 620) | ✅ | ✅ | · | ✅ | · | ✅ | · | · | · | ✅ | · | ✅ | · | · | [#289](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/289), [#323](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/323) |
| HP ProDesk 400 G9 desktop | ✅ | ✅ | · | · | · | · | · | · | n/a | · | n/a | ⚠️ | n/a | · | [#235](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/235) |
| HP EliteBook x360 1030 G3 (UHD 620) | ✅ | ✅ | ✅ | · | · | · | · | · | · | · | · | · | · | · | [#281](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/281) |
| HP ProBook 650 G1 | ✅ | ✅ | · | · | · | · | · | · | · | · | · | · | · | · | [#315](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/315) |
| HP Pavilion x360 14-dy0xxx | ✅ | ✅ | · | · | · | · | · | · | · | · | · | · | · | · | [#465](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/465) |
| HP Z2 Mini G9 (i9-14900K, NVIDIA RTX A2000 12GB, GA106) | ✅ | ✅ | · | · | · | ✅ | · | · | n/a | · | n/a | 🔧 | n/a | · | [#560](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/560) |
| HP ZBook 15 (i7-4700MQ, HD 4600 + Quadro K610M) | 🔧 | · | · | · | · | · | · | · | · | · | · | · | · | · | [#638](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/638) |
| HP EliteBook 830 G6 | ✅ | · | · | · | · | · | · | · | · | · | · | · | · | · | [#619](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/619) |
| HP 15-fc0xxx (Ryzen 5 7520U, Radeon 610M) | ⚠️ | · | ⚠️ | · | · | · | · | · | · | · | · | · | · | · | [#620](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/620) |
| HP Laptop 14-dq | ✅ | · | · | · | · | · | · | · | · | · | · | · | · | · | [#635](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/635) |
| HP EliteDesk 705 G5 SFF (Ryzen 5 PRO 3400G, Radeon Vega 11) | ✅ | ✅ | · | · | · | · | · | · | n/a | · | n/a | · | n/a | · | [#467](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/467) |
| HP 15s-du3xxx (i3-1115G4) | ⚠️ | ✅ | · | · | · | · | · | · | · | · | · | · | · | · | [#666](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/666) |
| HP 15-dw3018nk (1366x768) | ⚠️ | ✅ | · | · | · | · | · | · | · | · | · | · | · | · | [#658](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/658) |
| Huawei MateBook 2016 HZ-W19 (m5-6Y54, HD 515, ALC298, Broadcom BCM4356) | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | · | ✅ | ✅ | ✅ | ✅ | · | [#322](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/322), [#409](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/409), [#483](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/483), [#525](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/525) |
| Huawei MateBook E 2023 (DRR-WXX, i7-1260U, OLED) | ⚠️ | ❌ | · | · | · | · | · | · | · | · | · | · | · | · | [#379](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/379) |
| Huawei MateBook 14 KLVL-WXX9 (Ryzen 7 4800H, Radeon Vega 7) | ✅ | · | · | · | · | ✅ | ✅ | · | · | · | · | · | · | · | [#632](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/632), [#640](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/640) |
| Infinix INBOOK X3 Slim (i3-1215U, Synaptics SYNA3602 touchpad) | ✅ | ✅ | 🔧 | · | · | · | · | · | · | 🔧 | · | ✅ | · | · | [#480](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/480), [#524](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/524), [#536](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/536) |
| Laptops with an Intel Celeron N4020 and an Intel N95 | ✅ | ✅ | · | · | · | · | · | · | · | · | · | · | · | · | [#95](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/95) |
| Intel N200 laptop (Alder Lake-N) | ✅ | ✅ | · | ✅ | · | · | · | · | n/a | 🔧 | · | · | · | · | [#453](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/453) |
| Lenovo IdeaPad 3 (Ryzen 7 5700U) | ⚠️ | ✅ | 🔧 | ✅ | ✅ | · | · | ❌ | · | · | · | · | · | · | [#251](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/251) |
| Lenovo E73z (4th gen Core i5) | ❌ | ✅ | · | ✅ | ✅ | · | · | ❌ | · | · | · | · | · | · | [#9](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/9) |
| Lenovo ThinkPad E15 Gen 4 (Intel) | ✅ | ✅ | · | ❌ | · | · | · | · | · | · | · | · | · | · | [#2](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/2) |
| Lenovo ThinkPad X220 (i5-2410M, HD 3000, Intel AX200 Wi-Fi and Bluetooth), legacy BIOS only | ✅ | ✅ | · | ✅ | ✅ | ✅ | · | · | n/a | ✅ | · | · | · | n/a | [#299](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/299), [#470](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/470) |
| Lenovo ThinkPad L13 Yoga Gen 1 (i3-10310U, UHD 620) | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ⚠️ | ✅ | · | [#153](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/153) |
| Lenovo IdeaPad 5 14ALC05 (Ryzen, ALC257 + ACP DMIC) | ✅ | · | · | · | · | ✅ | ✅ | · | · | ✅ | · | · | · | · | [#303](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/303), [#512](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/512) |
| Lenovo IdeaPad Pro 5 14ACN6 (Ryzen 7 5800U) | ✅ | · | · | ✅ | · | · | · | · | · | · | · | · | · | · | [#268](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/268) |
| Lenovo IdeaPad Flex 5 14ARE05 (Ryzen 5 4500U, Wacom touch) | ✅ | · | · | · | · | 🔧 | · | · | 🔧 | · | · | ✅ | · | · | [#119](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/119), [#136](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/136) |
| Lenovo IdeaPad Flex 5 14ITL05 (82HS, i5-1135G7, Iris Xe + NVIDIA GPU) | ✅ | ✅ | ✅ | · | ✅ | · | ✅ | · | ✅ | ⚠️ | · | ⚠️ | · | · | [#357](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/357), [#648](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/648) |
| Lenovo 81DC (i3-7100U, HD 620 + Radeon 530) | ✅ | ✅ | · | · | · | · | · | · | · | · | · | · | · | · | [#187](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/187), [#192](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/192) |
| Lenovo Chromebook 500e Gen 3 (Boten) | ✅ | · | ✅ | · | · | ✅ | ✅ | · | · | · | · | · | · | · | [#197](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/197), [#259](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/259), [#271](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/271) |
| Lenovo ThinkPad (i7-5500U, Radeon R7 M260) | ✅ | ✅ | · | · | · | · | · | · | · | · | · | ✅ | · | · | [#366](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/366) |
| Lenovo Legion Go 2 (Ryzen Z2 Extreme, Radeon 890M) | ✅ | ✅ | ⚠️ | ✅ | · | ✅ | · | · | ✅ | 🔧 | · | · | · | · | [#236](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/236), [#265](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/265), [#337](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/337), [#471](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/471), [#550](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/550), [#643](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/643) |
| Lenovo Legion R7000PA 2021 (Ryzen 7 5800H, Radeon RX 6600M) | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | · | ✅ | · | · | · | · | [#398](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/398) |
| Lenovo ThinkPad T470s (i5 6th gen, 8 GB) | ✅ | ✅ | ✅ | · | ✅ | ✅ | · | · | · | ⚠️ | · | ✅ | · | · | [#478](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/478), [#489](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/489), [#500](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/500), [#515](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/515) |
| Lenovo ThinkPad X380 Yoga (20LJS33500, i5-8350U, UHD 620, Wacom pen) | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | 🔧 | 🔧 | ✅ | · | [#479](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/479), [#526](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/526) |
| Lenovo ThinkPad T540p (Core i5) | ✅ | ✅ | · | · | · | · | · | · | · | · | · | · | · | · | [#495](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/495) |
| Lenovo IdeaPad V15 (i5-1235U) | ✅ | · | ⚠️ | · | ✅ | · | · | · | · | · | · | · | · | · | [#464](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/464), [#472](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/472), [#473](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/473), [#474](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/474), [#475](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/475) |
| Lenovo E41-25 (81FS, AMD PRO A4-4350B, Radeon R4) | ⚠️ | ✅ | · | · | · | · | · | · | · | · | · | · | · | · | [#435](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/435), [#523](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/523), [#618](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/618) |
| Lenovo IdeaPad Flex 5i Chromebook Gen 6 (Lillipup, 13ITL6, eMMC) | ❌ | · | · | · | · | · | · | · | · | · | · | · | · | · | [#482](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/482), [#610](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/610) |
| Lenovo Legion Go (Ryzen Z1 Extreme) | ✅ | ✅ | · | · | · | · | · | · | · | · | ✅ | · | · | · | [#477](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/477) |
| Lenovo 83DV (i5-13450HX) | 🔧 | · | · | · | · | · | · | · | · | · | · | · | · | · | [#497](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/497) |
| Lenovo IdeaPad 3 (board LNVNB161216) | ✅ | · | · | · | · | · | · | · | · | · | · | · | · | · | [#201](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/201) |
| Lenovo V570c | ⚠️ | · | · | · | · | · | · | · | · | · | · | · | 🔧 | · | [#284](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/284) |
| Lenovo ThinkBook 21DM (i5-1235U, Samsung PM9B1 second SSD) | ✅ | · | · | · | · | · | · | · | · | · | · | ✅ | · | · | [#121](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/121), [#351](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/351) |
| Lenovo IdeaPad MIIX 510-12ISK (i3-6100U, HD 520, IPU3 cameras) | ✅ | ✅ | ✅ | · | ✅ | · | · | ❌ | ⚠️ | · | ⚠️ | ✅ | · | · | [#553](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/553), [#566](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/566), [#600](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/600), [#646](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/646), [#651](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/651) |
| Lenovo Legion 5 17ACH6H (Ryzen, Radeon + GeForce RTX 3060) | ✅ | ✅ | ⚠️ | · | · | · | · | · | · | · | · | · | · | · | [#542](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/542), [#565](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/565), [#567](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/567), [#596](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/596) |
| Lenovo Chromebook 500e Gen 2 (Phaser360, Celeron N4120) | ✅ | · | · | · | ✅ | ✅ | ✅ | · | · | · | · | · | · | · | [#513](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/513), [#514](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/514), [#555](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/555) |
| Lenovo Chromebook 500e Yoga Gen 4 (Pujjo, RT5682) | ✅ | · | · | · | · | ❌ | · | · | · | · | · | · | · | · | [#686](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/686) |
| Lenovo LOQ (i5-13420H, GeForce RTX 3050) | 🔧 | · | · | · | · | · | · | · | · | · | · | · | · | · | [#494](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/494) |
| Lenovo ThinkPad X12 Detachable (i5-1130G7) | ✅ | · | · | · | · | · | · | · | · | · | · | · | · | · | [#494](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/494) |
| Lenovo IdeaPad Slim 5 14AGP11 (Ryzen AI 7 445, Conexant SN6140) | ✅ | · | · | · | · | · | 🔧 | · | · | · | · | · | · | · | [#650](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/650) |
| Lenovo G480 | ⚠️ | · | · | · | · | · | · | · | · | · | · | · | · | · | [#574](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/574) |
| Lenovo ThinkPad P14s Gen 6 (21QU, Core Ultra 7 265H, Intel Arc graphics) | ✅ | ✅ | · | · | · | · | · | · | · | · | · | · | · | · | [#661](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/661) |
| Lenovo IdeaPad 330-14IKB (Core i3 7th gen) | ✅ | · | · | · | ⚠️ | · | ✅ | · | · | · | · | · | · | · | [#663](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/663) |
| Lenovo ThinkPad T14 Gen 1 AMD (Ryzen 5 PRO 4650U) | ✅ | · | · | · | · | · | · | · | · | · | · | · | · | · | [#667](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/667), [#668](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/668) |
| MECHREVO Jiaolong X6xR55xK-B2 (Ryzen 9 8940HX, Radeon 610M + GeForce RTX 5060 Laptop) | ⚠️ | 🔧 | · | · | · | · | · | · | · | · | · | · | · | · | [#682](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/682) |
| Microsoft Surface Pro 5 | ✅ | ✅ | · | ✅ | · | ✅ | · | 🔧 | ✅ | ✅ | · | · | ✅ | · | [#10](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/10), [#61](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/61), [#576](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/576) |
| Microsoft Surface Pro 7 (i7-1065G7, 16 GB) | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ❌ | ✅ | ✅ | ✅ | ✅ | ✅ | · | [#18](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/18), [#28](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/28), [#29](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/29), [#30](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/30), [#31](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/31), [#36](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/36), [#166](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/166), [#173](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/173), [#190](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/190), [#199](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/199) |
| Microsoft Surface Pro 9 (i7-1265U, Iris Xe, 16 GB) | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ⚠️ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | [#19](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/19), [#124](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/124), [#128](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/128), [#129](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/129), [#130](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/130), [#196](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/196), [#198](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/198), [#222](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/222), [#223](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/223), [#228](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/228), [#241](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/241), [#242](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/242), [#243](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/243), [#245](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/245), [#250](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/250) |
| Microsoft Surface Pro 7+ (i5-1135G7) | ✅ | · | · | · | ✅ | · | · | · | · | ✅ | · | · | · | · | [#354](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/354), [#493](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/493), [#494](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/494) |
| Microsoft Surface Pro 6 | ✅ | · | · | · | · | ⚠️ | ❌ | ⚠️ | ⚠️ | · | · | 🔧 | 🔧 | · | [#391](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/391), [#466](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/466) |
| Microsoft Surface Go 2 (m3-8100Y, BOE 1920x1280 panel) | ✅ | ✅ | ✅ | 🔧 | ✅ | 🔧 | · | 🔧 | ✅ | ✅ | ✅ | ❌ | · | · | [#2](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/2), [#18](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/18), [#23](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/23), [#24](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/24), [#54](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/54), [#57](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/57), [#60](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/60), [#62](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/62), [#63](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/63), [#75](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/75), [#93](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/93), [#113](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/113), [#238](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/238), [#270](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/270) |
| Microsoft Surface Go 4 (Intel N200) | ✅ | ✅ | ⚠️ | ✅ | · | · | 🔧 | ⚠️ | ⚠️ | ✅ | 🔧 | · | · | ✅ | [#16](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/16), [#17](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/17), [#18](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/18), [#19](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/19), [#20](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/20), [#21](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/21), [#445](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/445), [#446](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/446), [#558](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/558) |
| Microsoft Surface Laptop Go 2 | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | · | ✅ | ✅ | ✅ | · | ✅ | ✅ | · | [#44](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/44), [#48](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/48) |
| Microsoft Surface Go 1 LTE (Pentium Gold 4415Y) | ✅ | · | · | · | 🔧 | · | · | ⚠️ | · | · | ✅ | ⚠️ | ⚠️ | · | [#426](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/426), [#460](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/460), [#623](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/623) |
| Microsoft Surface Go (1st gen, Pentium Gold 4415Y) | ✅ | ✅ | ⚠️ | · | 🔧 | · | · | · | · | · | · | · | · | · | [#74](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/74), [#125](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/125), [#556](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/556) |
| Microsoft Surface Go 3 | ✅ | · | · | · | · | · | · | ✅ | · | · | · | · | · | · | [#445](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/445), [#558](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/558) |
| Microsoft Surface Pro 3 (Core i3 or i5-4300U, HD 4400, Marvell 88W8897) | ✅ | · | ✅ | ✅ | · | · | · | · | · | · | · | ✅ | · | · | [#119](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/119), [#537](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/537), [#538](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/538), [#539](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/539), [#559](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/559), [#570](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/570) |
| Microsoft Surface Laptop 7 for Business (Intel Lunar Lake, SoundWire RT721, IPU7) | ✅ | 🔧 | ✅ | ✅ | ✅ | 🔧 | 🔧 | 🔧 | ✅ | 🔧 | · | · | ✅ | · | [#562](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/562), [#576](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/576), [#628](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/628), [#629](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/629) |
| Microsoft Surface Laptop (1st gen) | ✅ | · | · | · | · | · | · | · | · | ✅ | · | · | · | · | [#534](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/534), [#641](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/641) |
| Mobile Demand rugged laptop, Flex10A (Atom, 4 GB, 10.1" 1280x800, detachable dock) | ✅ | · | · | ✅ | ✅ | ✅ | ✅ | · | 🔧 | ⚠️ | · | · | · | · | [#294](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/294) |
| Mobile Demand Flex10 tablet, first edition (Bay Trail, 32-bit UEFI, BCM43241) | ✅ | · | · | ✅ | · | · | · | · | · | · | · | · | · | · | [#407](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/407) |
| MSI GF75 Thin 10SC (i5-10300H, UHD 630 + GeForce GTX 1650) | ✅ | ✅ | ✅ | · | · | · | · | · | · | · | · | · | · | · | [#76](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/76), [#77](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/77) |
| MSI Modern 15 F13MG (i3-1315U, USB webcam) | ✅ | ✅ | ⚠️ | · | · | · | · | 🔧 | · | · | · | · | · | · | [#472](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/472), [#476](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/476), [#505](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/505), [#520](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/520) |
| Samsung Galaxy Book 12 SM-W720 (i5-7200U, HD 620, OLED) | ✅ | ⚠️ | · | ✅ | 🔧 | 🔧 | · | ❌ | ✅ | · | · | · | 🔧 | · | [#154](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/154) |
| Samsung Chromebook 3 (CELES, Celeron N3060, 4 GB) | ✅ | ✅ | · | · | ✅ | ⚠️ | · | · | · | · | · | ✅ | · | · | [#425](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/425), [#563](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/563), [#564](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/564) |
| Samsung Chromebook 4 (bluebird, MrChromebox UEFI firmware) | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | n/a | ✅ | n/a | ✅ | ✅ | ✅ | · |
| Samsung Galaxy Book4 NP750XGJ (i5-1335U, Iris Xe) | 🔧 | ✅ | · | · | · | · | · | · | · | · | · | · | · | · | [#353](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/353), [#378](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/378), [#399](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/399), [#411](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/411), [#494](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/494) |
| Samsung ATIV Book 8 NP870Z5E (i7-3635QM, HD 4000 + Radeon HD 8870M) | ⚠️ | 🔧 | · | · | · | · | · | · | · | · | · | · | · | · | [#209](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/209) |
| Tecno MEGABOOK K16 (Ryzen 5 5625U, Realtek RTL8822CE) | ✅ | · | · | · | · | 🔧 | · | · | · | · | · | ❌ | · | · | [#585](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/585), [#603](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/603) |
| Toshiba Portégé Z20t-C (detachable dock, two batteries) | ✅ | · | · | · | · | · | · | · | · | ✅ | · | · | 🔧 | · | [#557](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/557), [#581](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/581), [#582](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/582) |
| Valve Steam Deck (Jupiter) | ✅ | ⚠️ | · | · | 🔧 | ✅ | ✅ | · | ✅ | · | 🔧 | · | · | · | [#283](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/283), [#300](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/300), [#434](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/434), [#580](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/580) |
| Xiaomi Mi Pad 2 (Atom x5-Z8500, Broadcom BCM4356) | ✅ | ✅ | · | ✅ | ⚠️ | 🔧 | 🔧 | · | · | · | · | · | 🔧 | · | [#73](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/73), [#579](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/579) |
| Desktop, i7-7700K + Radeon RX 5500 XT | ✅ | ✅ | · | · | · | · | · | · | n/a | · | n/a | · | n/a | · | [#11](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/11), [#282](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/282) |
| Desktop, Gigabyte A520M K V2 (Ryzen 5 5600G, Radeon Vega, ALC897, RTL8111), two monitors | ✅ | ✅ | ✅ | n/a | n/a | ✅ | ✅ | n/a | n/a | ✅ | n/a | ⚠️ | n/a | · | · |
| Desktop, Gigabyte B550M AORUS ELITE (Ryzen 7 5800X, Radeon RX 7600, ALC897, RTL8111) | ✅ | ✅ | ✅ | n/a | n/a | ✅ | ✅ | n/a | n/a | ✅ | n/a | ✅ | n/a | ✅ | · |
| Desktop, H81M-DGS (i5-4440) + GeForce GTX 660 (nouveau) | ✅ | ⚠️ | · | · | · | · | · | · | · | · | · | · | · | · | [#340](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/340) |
| Desktop, ASRock A620M-HDV/M.2 (Ryzen, GeForce RTX 4060) | ✅ | ⚠️ | · | · | · | · | · | · | n/a | · | n/a | · | n/a | · | [#424](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/424) |
| Desktop, i5-10400 (UHD 630) + GeForce RTX 3050, Intel AC 7265 Wi-Fi | ✅ | ✅ | · | ✅ | · | · | · | n/a | n/a | ✅ | n/a | · | n/a | · | [#290](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/290), [#561](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/561) |
| Desktop, Gigabyte B460M DS3H (i5-10400, UHD 630 + GeForce RTX 3060) | ⚠️ | ⚠️ | · | · | · | ⚠️ | · | n/a | n/a | · | n/a | · | n/a | · | [#437](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/437) |
| Desktop, i5-14600KF + GeForce RTX 4060 Ti | ✅ | 🔧 | · | n/a | n/a | · | · | · | n/a | · | n/a | · | n/a | · | [#492](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/492), [#533](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/533) |
| Desktop, Ryzen 5 3500X + GeForce RTX 2060 | ✅ | ✅ | · | · | · | · | · | · | n/a | · | n/a | · | n/a | · | [#627](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/627) |
| Desktop, MSI H81M-P33 (Celeron G1840) | ✅ | ✅ | · | · | · | · | · | · | n/a | 🔧 | n/a | · | n/a | · | [#452](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/452) |
| Desktop, AMD A10-7800B (Radeon R7) | ✅ | ✅ | · | · | · | · | · | · | n/a | · | n/a | · | n/a | · | [#444](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/444) |
| Desktop, Radeon RX 570 | ⚠️ | 🔧 | · | · | · | · | · | · | n/a | · | n/a | · | n/a | · | [#504](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/504) |
| Desktop, ASUS P8H61-M LX3 (i5-3450, Radeon HD 5670 or GeForce GT 640), legacy BIOS | ✅ | ⚠️ | · | · | · | · | · | · | n/a | · | n/a | · | n/a | n/a | [#519](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/519) |
| Desktop, Gigabyte H610M K DDR4 (i5-12400F, GeForce GT 730), two monitors | ✅ | ⚠️ | · | · | · | · | · | · | n/a | · | n/a | · | n/a | · | [#669](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/669) |
| Desktop, ASUS ROG Crosshair X870E Glacial (Ryzen 9 9950X3D, Radeon graphics over USB4, MediaTek MT7927) | ✅ | ✅ | · | ✅ | 🔧 | · | · | · | n/a | · | n/a | · | n/a | ✅ | [#665](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/665) |
| Desktop, i5-3330 + Radeon HD 7000 series (HD 2500 on the CPU) | ✅ | · | · | · | · | · | · | · | n/a | · | n/a | · | n/a | · | [#631](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/631) |
| VMware Workstation 16, 17 and 26H1 (3D acceleration on) | ✅ | ✅ | ⚠️ | · | · | ⚠️ | · | · | · | ⚠️ | · | · | · | · | [#7](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/7), [#22](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/22), [#50](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/50), [#51](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/51), [#70](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/70), [#212](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/212), [#442](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/442), [#443](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/443), [#607](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/607), [#672](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/672), [#690](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/690) |
| Oracle VirtualBox 7.2 (VMSVGA, 3D acceleration on) | ✅ | ✅ | · | · | · | · | · | · | · | · | · | · | · | · | [#34](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/34), [#211](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/211) |
| QEMU/KVM (`virtio-vga-gl`, OVMF) | ✅ | ✅ | ⚠️ | · | · | · | · | · | 🔧 | · | · | · | · | ✅ | [#159](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/159), [#169](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/169) |
| Proxmox VM (Standard VGA or VirtIO-GPU) | ✅ | ✅ | · | · | · | · | · | · | · | · | · | · | · | · | [#358](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/358) |
| TrueNAS VM | ✅ | · | · | n/a | n/a | · | · | n/a | n/a | · | n/a | · | n/a | · | [#358](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/358) |
| Microsoft Hyper-V (Generation 1 and 2) | ✅ | ✅ | · | · | · | · | · | · | · | ⚠️ | · | · | · | · | [#202](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/202), [#594](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/594) |

### General notes & per-device test reports

- **YouTube AV1 on Intel (#472, open):** if hardware AV1 shows blocky artifacts on Intel GPUs, switch to software video decoding with `su -c 'setprop persist.vendor.pc.hwvideo 0'` and restart.
- **KernelSU on Intel 11th gen+ (#494):** fixed from build `20261222-0922` onward.

<details>
<summary>Detailed per-device & VM test reports (click to expand)</summary>

Notes:

- **KernelSU on Intel 11th gen and newer**: on 20261221-1630 the kernel panicked a few seconds into boot (CET/IBT).
  20261222-0749 turned KernelSU off by default and 20261222-0922 ships the fixed module. The Samsung Galaxy Book4,
  Axioo Hype 5 G12, Lenovo 83DV, Acer Aspire 3 A315-59 and Lenovo LOQ have not confirmed it yet. The ThinkPad X12
  Detachable, Surface Pro 7+, MSI Modern 15 F13MG and Dell Precision 3560 boot with it ([#494](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/494)).
- **YouTube AV1 on Intel** ([#472](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/472)), open: with hardware decoding the picture breaks into blocks for a moment on
  several Intel PCs (Lenovo IdeaPad V15, MSI Modern 15 F13MG, Infinix INBOOK X3 Slim, Dell Precision 3560, Surface
  Go 4), also after the decoder fixes of 20261223-0927. To decode in software, run
  `su -c 'setprop persist.vendor.pc.hwvideo 0'` and restart.
- **Clicks inside app windows** (Intel N200 laptop, ASUS VivoMini VC65, desktop with the MSI H81M-P33): on
  20261219-0922 clicks only worked on the taskbar when the PC started without a lock screen. Fixed in
  20261220-0805, not confirmed ([#452](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/452), [#453](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/453)).
- **Acer Veriton X4110G**: every game went black and closed (ANGLE over Vulkan on Kaveri). The fix is in
  20261219-0922, not confirmed ([#429](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/429)).
- **Acer Aspire Vero AV16-71P**: the speakers were silent once and worked after a restart. Wired and Bluetooth audio
  work ([#457](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/457)).
- **Acer Nitro**: video restarted the screen on 20261128-1319, fixed in 20261128-1800. The Radeon draws.
- **Acer Nitro V15-41**: dual boot with Windows. It starts after deleting the old LineageOS entry with
  `bcdedit /delete {id}`, turning on the F12 boot menu, setting a supervisor password and adding
  `EFI\LineageOS\grubx64.efi` under "Select an UEFI file as trusted for executing" in the firmware setup ([#590](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/590)).
- **Acer Aspire S5-391**: Wi-Fi stayed off before 20261130-0804, which fixed it. USB tethering works.
- **Acer Chromebook Spin 11 R751T**: hardware video, the built-in microphone (its gain started at 0) and Elan
  tap-to-click are confirmed on 20261203. On battery the CPU no longer drops to 398 MHz (confirmed on 20261219-0922).
  The internal eMMC is no longer taken as an SD card ([#85](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/85), [#304](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/304), [#311](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/311)).
- **Acer Chromebook Spin 311 R721T**: only HDMI audio played because the I2S driver did not load. 20261227-2101 loads
  it and makes the built-in card card 0, and 20261228-1403 opens it with the 2 periods the ACP takes: the speakers and
  the microphone work, confirmed ([#604](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/604), [#671](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/671)).
- **Acer TravelMate P414**: the speakers play, but quieter than on Windows, which adds its own sound enhancement; every
  level is already at the top. Shopee's face check could not open the camera; the fix (recording profiles for the old
  camera API) is a test patch and the next update, not confirmed. Higgs Domino closes itself at its login screen after
  checking the device ([#691](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/691)).
- **Apple MacBook Pro 7,1 and MacBook 5,3**: the Core 2 Duo has no SSE4.2, so `init` stops at its first such
  instruction (see [Processor requirements](Hardware-Graphics-and-Video#processor-requirements)). Not supported ([#158](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/158)).
- **Apple MacBook Air 7.2**: speakers and microphone work since the CS4208 fix (20261209-1019). The FaceTime HD
  camera works after the firmware download ([#185](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/185)). Sleep works on 20261217-1600 ([#326](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/326)). A worn battery stopped
  at 71%; from 20261218-1727 the level counts against its current size, not confirmed ([#408](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/408)).
- **Apple MacBook 10,1**: the headphones work and the speakers are silent. Their TDM amplifier needs a driver that
  mainline does not have, and it plays at 44.1 kHz only; the next build carries one (`kernel/patches/0120`, with the
  44.1 kHz audio policy), not confirmed. Since 20261228-1403 a click on the trackpad no longer restarts
  the system, and two-finger scroll and three- and four-finger gestures work (`applespi`). Deep sleep works without
  extra settings, with the lid and from the menu: the Apple NVMe stays out of D3cold. In deep sleep the BCM4350 Wi-Fi
  was lost once in 26 suspends until a restart, still open ([#676](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/676), [#677](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/677), [#678](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/678)).
- **Apple MacBook Pro 15" Late 2013** (HD 4000 + NVIDIA): boots from the installed disk with `apple_gmux.igd=1`,
  built in since 20261212-1256. Sound, restart and shutdown work on the Intel GPU ([#277](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/277)). The BCM43602 Wi-Fi works
  ([#100](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/100)). Protected video in Chrome works since 20261224-0800 ([#439](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/439)).
  A second MacBook Pro Late 2013 (4 GB) sleeps with **Sleep trace** on and hangs on a black screen with it off ([#326](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/326)).
- **Apple MacBook Pro 13" 2016**: black screen before the kernel prints anything. Closed without answers to the
  tests ([#432](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/432)).
- **Apple MacBook Pro 11,5**: the Radeon drives the panel by default (the Intel GPU switch is an experimental ISO
  entry). The keyboard backlight level was stuck at 50% and Terminal does not scroll with the touchpad ([#189](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/189)).
- **Apple MacBook Pro 13" 2014 and 2015**: a stick written with balenaEtcher stopped on a black screen. Rewritten
  with Rufus and reinstalled, both work. An update needs about 6 GB free on the partition ([#206](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/206)).
- **ASUS X550CC**: no longer needs `nouveau.modeset=0` ([#454](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/454)). The HD 4000 draws and the GT 720M is not used. The
  pointer stutters while Chrome keeps the HD 4000 busy. The speakers crackle at high volume and the left one is
  louder ([#372](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/372)). The webcam keeps disconnecting, also on Windows and Linux, so it looks like the hardware ([#633](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/633)).
- **ASUS X550JF**: the HD 4600 draws and the GeForce 930M is not used (nouveau cannot raise its clocks). Unity games
  ran out of Vulkan memory on the HD 4600 (Oxide Survival Island). In the next update the Intel HD 2500 to 5000 draw
  games with OpenGL ES, and Vulkan on them is an option, off by default. Arena Breakout still crashes, its ARM version
  runs ([#664](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/664)).
- **ASUS X454Y**: the speakers play nothing but the headphone jack does. The microphone and the webcam pass
  Diagnostics but not the Camera app or Chromium ([#279](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/279)).
- **ASUS Transformer T100TA**: start the ISO through Ventoy in GRUB2 mode and copy a 32-bit GRUB to
  `EFI/BOOT/BOOTIA32.EFI` after installing. The camera is wired to the image processor inside the Bay Trail
  graphics, which the driver cannot reach. A USB webcam works ([#288](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/288), [#350](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/350)).
- **ASUS Transformer T100HAN**: froze at random from the deep CPU sleep states and runs stable with
  `intel_idle.max_cstate=1`. Since 20261219-0922 they are off by default on this model, not confirmed ([#422](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/422)).
- **ASUS ROG Flow Z13 2025**: sleep reaches S0i3 and the battery lasts well. A second monitor works. Three- and
  four-finger swipes switch desks on 20261227-2101 (four fingers with Settings > System > Touchpad > Four-finger swipe
  switches desks). YouTube in Chrome goes blurry when the quality changes. Video drew a lot of power because the
  display woke on every refresh and the chosen rate was also the minimum (180 Hz). 20261228-1403 draws less power
  for video. After a long idle the screen stuttered at a very low refresh rate, and turning variable refresh off froze
  it; the Panel Replay fix (`kernel/patches/0119`) is in the next update, not confirmed. The front camera works in Meet
  and Teams. The rear camera goes through AMD's camera processor (ISP 4.1), which has no driver yet, so apps that need a
  rear camera, such as ChatGPT's QR scanner, cannot use it ([#685](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/685)) ([#681](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/681)).
  One owner found the system slow after the 20261222 updates, logs asked ([#486](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/486), [#624](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/624)).
- **ASUS Vivobook 16 X1607CA**: hardware video showed a green picture. The fix is in 20261208-1001, not confirmed.
  `setprop persist.vendor.pc.hwvideo 0` decodes in software ([#215](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/215)).
- **ASUS Vivobook Pro 15 K6502HC**: the speakers are often silent after boot or wake, fix for the next update.
  The Fn keys stop after every wake, still open ([#552](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/552)).
- **Asus X102B**: amdgpu works, but only about 1.5 GB of RAM is left (512 MB is reserved for the GPU), too little for
  Android 17 ([#32](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/32)).
- **Asus A412DA**: boots with UEFI. Wi-Fi on 5 GHz, Bluetooth with aptX, the keyboard backlight, USB-C, HDMI, the
  headphone jack, the camera, the function keys and the charge limit work. The fingerprint reader does not. Sleep from
  the screen timeout sometimes needs a forced restart.
- **Bmax Y11 Plus**: speakers and headphone jack work since 20261222-1705. A TV app stopped playing with the
  hardware decoder, fix for the next update ([#531](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/531)).
- **Chuwi UBook Pro**: **Show on-screen keyboard** (Settings > System > Keyboard) makes the keyboard show, and the
  volume keys work in tablet mode ([#152](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/152)). The touch screen and its pen work ([#421](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/421)). The accelerometer X and Y are
  swapped: a mount matrix property must be set once by hand ([#43](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/43)). The screen turned on after every alarm wake,
  fix not confirmed ([#127](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/127)). The boot menu needs a keyboard. Settings can restart into another boot entry.
- **Chuwi MiniBook X**: the touchpad (a firmware key turns it off and on), the volume and brightness keys, the camera
  rotation and the arrow keys work. Folding it switches to tablet mode ([#142](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/142), [#150](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/150)).
- **Gateway GWTC116-2** (11.6" 2-in-1): the touch screen works once its firmware is downloaded (the first start with an
  unmetered network), and the screen turns the right way. Its firmware has no tablet mode switch: kernel patch `0108`
  makes one from the accelerometers in the lid and the base, for **Tablet mode on fold**
  ([PR #662](https://github.com/mateusseiboth/android_device_pc_x86_64/pull/662)).
- **Chuwi Hi12**: VP9 played in software. Hardware video through i965 is in since 20261224-0800, not confirmed.
  Auto-rotate works only after setting the accelerometer mount matrix by hand ([#614](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/614)).
- **Dell Inspiron N5110**: starts with nouveau's default settings; `nouveau.modeset` and `nouveau.atomic` are not
  needed (modesetting and atomic are on by default, `kernel/patches/0012`). Its HDMI port is on the GT 525M, so
  with the laptop screen off everything draws on nouveau. Wi-Fi, Bluetooth, sleep, speakers
  and USB tethering work. Video plays in software only and the CPU runs hot. Two finger scrolling on the ALPS
  touchpad broke into pointer moves and taps, and apps that need an RGBA screen format (CPU-Z, Device Info HW)
  closed with `No config chosen` on nouveau: both fixed for the next build, not confirmed
  ([#703](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/703)). Chromium
  needs Vulkan and closes on the HD 3000, Firefox works ([#1](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/1)).
- **Dell Latitude 7490**: sleeps with the SD card reader disabled in the firmware setup. With it on, the reader
  wakes the PC. The screen turning on after an alarm wake is fixed in 20261211-1911, not confirmed ([#286](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/286)).
- **Dell Latitude E5250**: Wi-Fi (Intel 7265) was slow, and on 20261215-1639 it works ([#338](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/338), [#392](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/392)).
- **Dell Chromebook 11 3189**: speakers and the jack work on 20261221-0838, and the headset microphone since
  20261224-2034. The camera app closes right after opening, and screen recording shows a glitched band ([#548](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/548)). Elan
  tap tuning is in 20261218-0710, not confirmed ([#396](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/396)).
- **Dell Chromebook 11 3180** (Kefka, RT5650): only the left speaker plays. With a cable already in the jack at boot
  there is no sound until it is plugged again ([#634](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/634)). The internal microphone moved to DMIC2, not confirmed ([#541](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/541)).
  Copying to the eMMC and the SD card fails in Files, a USB stick works ([#543](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/543)).
- **Dell Latitude E6430**: Wi-Fi uses Broadcom's `wl` driver since 20261224-2034. Use WPA2 with AES, since WPA with
  TKIP stops at 54 Mbps ([#532](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/532)). The ALPS filter of 20261218-0710 fixed the shaking pointer ([#403](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/403)). Asleep, only Clock
  alarms wake it since 20261226-1213, but the fan keeps spinning ([#593](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/593)). On 20261228-1403 it never
  went to sleep with a USB mouse plugged in: the USB controller refused every try (`xhci_hcd 0000:00:14.0: PM: failed
  to suspend: error -16`), still open ([#696](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/696)).
- **Dell Latitude 3380**: Bluetooth, sound in games and video work ([#146](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/146)). Google's Camera works with its 16:9
  webcam since 20261222-0922 ([#502](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/502)).
- **Dell Latitude 7420**: the restart loop is fixed. The speakers were silent after boot until `pc-mixer 0` was run.
  The fix in 20261206-2336 is not confirmed ([#172](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/172)). The webcam shows as the front camera. The DW5829e GNSS sees
  satellites but too weak for a fix, the same as on Windows ([#161](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/161)).
- **Dell Latitude 7440**: boots. Nothing else reported ([#94](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/94)).
- **Dell Vostro 3420**: the installed system starts with "SATA Operation: RAID On" (Intel VMD). Some starts hung
  when Android picked the MX550, so the owner keeps `nouveau.modeset=0`. From Ventoy, use the GRUB2 mode. The
  microphone stutter is fixed (20261203-0803) and the camera records. No fingerprint reader support ([#53](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/53), [#72](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/72)).
- **Dell XPS 15 9575**: on 20261215 the reporter wrote that everything works as expected, Vulkan apps included.
  From Ventoy, use the GRUB2 mode ([#233](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/233)).
- **Dell Latitude 7320 Detachable**: speakers, Bluetooth audio, auto-rotation and video work ([#175](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/175), [#255](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/255)).
- **Dell Latitude 5510**: the live ISO boots, the installed system did not. No reply to the questions ([#46](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/46)).
- **Dell OptiPlex 390**: its UEFI does not start the system, legacy BIOS with MBR works. Fermi has no Vulkan, so
  some games stay black. The hard disk in ATA mode makes the first minutes slow ([#229](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/229), [#237](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/237)).
- **Dell Latitude 5175**: the analog sound card did not come up (HDMI only) and the IPU3 cameras need board data.
  Both fixes are in 20261222-1705, not confirmed ([#509](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/509), [#510](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/510)).
- **Dell Precision 3560**: on some starts only HDMI audio was left. A card reprobe is in 20261222-1705, not
  confirmed. Restarting is the workaround. The T500 is detected but the panel is on the Intel GPU ([#528](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/528)).
- **Dell Chromebook 3110**: headphones work since 20261225-1604. The headset microphone level from the same fix is
  not confirmed ([#568](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/568)).
- **Dell Latitude E6410**: nouveau draws without Vulkan. Chrome, Brave and WebView apps flicker, fix for the next
  update. Firefox works ([#588](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/588)).
- **Dell Latitude E5570**: the HD 520 draws and games run. `dell-wmi-sysman` made ueventd load modules about 37 times
  a second for the whole session, fixed in the next update. The pointer wobbles on the touchpad, still open ([#606](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/606)).
- **Dell Vostro 3501**: Linux apps went blurry with the display size below 100%. The next update adds 80% and 90% to
  Settings > Display > Scale and draws Linux apps pixel for pixel below 100% ([#670](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/670)).
- **Exo Winart WP13**: Wi-Fi goes off after sleep and does not come back. Bluetooth, sound, microphone and the touch
  screen do not work. The touchpad stops until the keyboard is attached again. No logs ([#291](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/291)).
- **Fujitsu Arrows Tap Q739**: Wi-Fi (Intel AC9560) drops while a video plays and while Bluetooth is in use. Root
  for other apps works ([#78](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/78)).
- **Fujitsu Lifebook U9311X**: auto-rotate never read the accelerometer, and the report was closed without logs.
  The first fold after each start is handled since 20261218-1727, not confirmed. The fingerprint reader has no Linux
  driver ([#414](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/414)).
- **HP 250 G4**: Bluetooth works since its BCM43142A0 firmware is downloaded on the first unmetered Wi-Fi ([#516](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/516)).
- **HP 255 G10**: the starts after the first one hung at "Starting Android". The fix is in 20261130-0804, not
  confirmed. Wi-Fi is a Realtek RTL8852BE. Ethernet works ([#12](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/12)).
- **HP 255 G7**: the reporter wrote that sound and the microphone work, but the log showed the codec did not
  answer at startup ([#234](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/234)).
- **HP 14s**: installed on ext4, on 20261128-1800. The built-in microphone (ALC236) and the webcam were not found. The
  fixes are in 20261130-0804 and 20261130-1450. Ctrl+Space changes the language of the on-screen keyboard only.
- **HP 245 G8**: installed on ext4 it starts. The freeze when the charger is unplugged is fixed (20261219-0922).
  Pinch zoom on the touchpad did not work in Chrome PDFs ([#410](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/410)).
- **HP Chromebook x360 11 G2 EE**: the touchpad registers input only when pressed. The microphone and the sensors
  did not work on 20261201-2051, no logs ([#84](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/84)).
- **HP Pavilion x360 14-dh0**: the boot loop is fixed since 20261203-0803. Auto-rotate and two-finger scroll work.
  With an extended HDMI monitor, windows flickered while dragged. More fixes are in 20261224-2034, not confirmed
  ([#341](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/341), [#438](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/438), [#507](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/507)).
- **HP Pavilion 15-eg1xxx**: Settings > System > Touchscreen turns the built-in touchscreen off ([#400](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/400)). The YouTube
  web app installed from Chrome hides the cursor. A normal tab works ([#401](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/401)).
- **HP ProBook 11 G2**: the close button of a notification banner opened the app. Fixed in 20261218-1727, not
  confirmed ([#419](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/419)).
- **HP ProDesk 400 G9**: after sleeping from inactivity the screen misbehaved after the next wake. No logs ([#235](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/235)).
- **HP Z2 Mini G9**: S3 sleep resumed about thirty times, then once the NVIDIA card's GSP firmware did not come back and the kernel crashed a few seconds later, which froze the PC. The crash is fixed (`kernel/patches/0116`), and the firmware's restart now gets the wait NVIDIA's driver gives it (`0117`). `setprop persist.vendor.pc.mem_sleep s2idle` remains a way around it ([#560](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/560)).
- **HP ZBook 15**: after setup every boot looped (the slow `hp_accel` input device). `module_blacklist=hp_accel`
  works around it, and the fix comes in the next update ([#638](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/638)).
- **HP 15s-du3xxx**: games run well. One start after Windows stopped at "cannot attach data.img: Read-only file
  system", and turning off Fast startup in Windows is the fix to try, not confirmed. Physics Wallah lectures do not
  play in the app or in Chrome, and Chrome in a Linux container has no sound, logs asked ([#666](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/666)).
- **HP 15-dw3018nk**: keyboard shortcuts do not work while Free Fire is full screen, and once the system did not start
  after a forced power off. Logs and a photo asked ([#658](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/658)).
- **HP 15-fc0xxx**: the normal entry stopped and the adb debugging entry started. YouTube glitched. No answer after
  20261225-1604 ([#620](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/620)).
- **Huawei MateBook 2016**: the GC5024 camera works since 20261221-0838. The fingerprint reader has no driver.
  The Folio keyboard's USB link drops now and then ([#483](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/483), [#525](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/525)).
- **Huawei MateBook E 2023**: the system boots, but the internal OLED panel stays dark. Closed without the debug log
  ([#379](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/379)).
- **Huawei MateBook 14 KLVL-WXX9**: speakers and microphone work since 20261226-1213. No fingerprint support ([#640](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/640)).
- **Infinix INBOOK X3 Slim**: the touchpad died after every suspend. A reset and retry is in 20261223-0927, no reply
  ([#536](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/536)).
- **Laptops with a Celeron N4020 and an N95**: idle CPU use is 0 to 3% on 20261203-1052 ([#95](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/95)).
- **Lenovo IdeaPad 3 (Ryzen 7 5700U)**: brightness works too. The integrated webcam is seen by the kernel, but no app
  finds a camera. Video restarted the screen before 20261128-1800, and that fix is not confirmed. After the 20261209 update the installed system went back to the boot menu, while the live USB
  works ([#251](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/251)).
- **Lenovo E73z**: on 20261209 the latest update stopped during start, while older ones worked. The camera shows as
  missing. No logs ([#9](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/9)).
- **ThinkPad E15 Gen 4**: the report does not say which ISO it was.
- **Lenovo ThinkPad X220**: legacy BIOS only. The HD 3000 (crocus), the AX200 Wi-Fi and Bluetooth, sound, the
  TrackPoint and the Fn keys work. From Ventoy, use Rufus in DD mode instead ([#299](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/299)). Chrome 159 from the Play Store
  needs Vulkan and closes. The bundled Chrome and Firefox work ([#470](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/470)).
- **Lenovo ThinkPad L13 Yoga Gen 1**: everything works, except that with the charger plugged in it wakes up right
  after sleeping ([#153](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/153)).
- **Lenovo IdeaPad 5 14ALC05**: speakers and the built-in microphone work ([#303](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/303)). The keyboard backlight keeps its
  Fn+Space level ([#512](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/512)).
- **Lenovo IdeaPad Pro 5 14ACN6**: the hotspot works and Wi-Fi comes back after it ([#268](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/268)).
- **Lenovo IdeaPad Flex 5 14ARE05**: the touchscreen stopped now and then until the next sleep. The fix is in
  20261207-1737, not confirmed. Game sound through MMAP has a fix in 20261204-1506, not confirmed ([#136](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/136)).
- **Lenovo IdeaPad Flex 5 (i5 11th gen)**: the default entry froze when the NVIDIA driver met a GPU without outputs.
  The fix is in 20261217-0910, and the owner uses it as the main system. Deep sleep hung, and sleep works after
  `setprop persist.vendor.pc.mem_sleep s2idle`. The video glitches are gone. Two Fn keys are not recognized and two
  others open the wrong apps. The keyboard light turned on again after Fn+Space turned it off, and the next update
  keeps the level set with Fn+Space
  ([#357](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/357), [#648](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/648)).
- **Lenovo 81DC**: boots to the desktop on the latest build ([#192](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/192)). **Lenovo Chromebook 500e Gen 3**: the built-in
  microphone and HEVC video work ([#197](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/197), [#271](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/271)).
- **Lenovo ThinkPad (i7-5500U, R7 M260)**: Vulkan apps and Chrome work since 20261215-1116, and it wakes from sleep
  ([#366](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/366)).
- **Lenovo Legion Go 2**: touch, sound, Wi-Fi and heavy games work, and the controller vibrates. The built-in
  trackpad fix of 20261209-2232 is not confirmed ([#236](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/236)). YouTube AV1 in Chrome goes blurry with the hardware
  decoder, so keep `persist.vendor.pc.hwvideo` at 0 for now ([#643](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/643)).
- **Lenovo Legion Go**: auto-rotate works since 20261221-0838 ([#477](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/477)).
- **Lenovo Legion R7000PA 2021**: display, video, Wi-Fi, Bluetooth, sound, microphone, camera, touchpad and keyboard
  work on 20261218-0710 ([#398](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/398)).
- **Lenovo ThinkPad T470s**: F8 to F12 do not do their icon actions yet. Keep **Sleep trace** off for faster wakes
  ([#515](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/515)).
- **Lenovo ThinkPad X380 Yoga**: the gyroscope reads smoothly and a paired Switch Pro Controller no longer cancels
  sleep since 20261222-1705, not confirmed. The fingerprint reader and the IR camera are not supported ([#526](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/526)).
- **Lenovo E41-25**: the slow AMD driver load and the "ESP FAILED" install are fixed and confirmed on 20261225-1604
  ([#435](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/435)). A second owner stopped at "cannot mount system.img" with the same ISO, no logs ([#618](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/618)).
- **Lenovo IdeaPad Flex 5i Chromebook Gen 6**: hangs at "pc-init: looking for install folder lineage". No logs
  ([#610](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/610)).
- **Lenovo Chromebook 500e Yoga Gen 4** (Pujjo, RT5682): the built-in speakers play only static, still open; a log
  of the stock setup is asked ([#686](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/686)).
- **Lenovo V570c**: it shut down during boot because the battery read 0%, and installed with the battery removed.
  No low battery shutdown while charging since 20261211-1911, not confirmed ([#284](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/284)).
- **Lenovo ThinkBook 21DM**: sleeps in S3. The freeze when the second SSD did not answer is fixed ([#121](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/121), [#351](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/351)).
- **Lenovo IdeaPad MIIX 510-12ISK**: the cameras are not detected yet. Auto-rotate stopped after S3 sleep until a
  restart (the accelerometer came back with another range), and with the Touch-first tablet UI the lower part of the
  portrait lock screen ignored touch after a landscape boot: fixes for the next update. In portrait, Home hides the
  apps pinned past the last slot that fits ([#646](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/646), [#651](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/651)).
- **Lenovo Legion 5 17ACH6H**: in dedicated GPU mode there is no hardware video decoding. In hybrid mode some
  H.264 clips failed (fix in 20261225-1604, not confirmed) and 4K VP9 stutters maximized ([#565](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/565), [#567](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/567)).
- **Lenovo IdeaPad Slim 5 14AGP11**: the microphone recorded silence from the wrong card, fix for the next update.
  Until then, `module_blacklist=snd_acp_legacy_mach` in System updates > Startup menu > Kernel options ([#650](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/650)).
- **Lenovo G480**: the live system did not find the USB stick until it was plugged again. The stick reset and the
  install fixes (Resize button) are in 20261226-1213, not confirmed ([#574](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/574)).
- **Lenovo ThinkPad P14s Gen 6**: the screen went black for a moment when it switched between 60 and 120 Hz while
  typing. Fixed in 20261228-1403, confirmed ([#661](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/661)).
- **Lenovo IdeaPad 330-14IKB**: Bluetooth media audio (A2DP) and the built-in microphone work. The microphone of a
  Bluetooth headset (HFP) records nothing, logs on 20261227-2101 asked ([#663](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/663)).
- **Lenovo ThinkPad T14 Gen 1 AMD**: the live system runs. The Synaptics `06cb:00bd` fingerprint reader and face
  unlock with the IR camera are not supported ([#667](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/667), [#668](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/668)).
- **MECHREVO Jiaolong X6xR55xK-B2**: in discrete GPU only mode (MUX) the screen blinked, because Mesa could not make
  any screen buffer on the RTX 5060 (NVK) and SurfaceFlinger restarted every few seconds. Fix in the next update ([#682](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/682)).
- **Mobile Demand rugged laptop**: Wi-Fi, Bluetooth, sound and microphone work. The detachable keyboard still drops
  now and then. The touch screen is treated as landscape since 20261215-1639, not confirmed ([#294](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/294)).
- **Mobile Demand Flex10 (first edition)**: Wi-Fi works with the BCM43241 settings file of 20261217-1600 ([#407](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/407)).
- **Microsoft Surface Pro 5**: Wi-Fi works since 20261130-0804, and touch keeps working after a suspend. The
  battery percentage shows ([#576](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/576)). The IPU3 camera support came in 20261219-0922, not tested on this model.
- **Microsoft Surface Pro 6**: the battery, charger and lid work since 20261217-1600 ([#391](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/391)). Sound crackles and
  voice typing stops after a second. The cameras work but look green in dim light (fix in 20261226-1213). Touch
  freezes often. The fixes for sleep and for the fast drain on battery are not confirmed ([#466](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/466)).
- **Microsoft Surface Pro 7**: touch keeps working after a suspend, the built-in microphones record with SOF, and
  the Type Cover counts as a keyboard. Sleep, ISH sensors with auto-rotation and the battery work ([#173](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/173), [#190](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/190)). One
  unit has Marvell Wi-Fi, another an Intel AX201. The camera does not work: the IPU4 (`8086:8a19`) has no driver.
- **Microsoft Surface Pro 9**: tested from 20261203 to 20261207 ([#198](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/198)), installed next to Windows 11, Secure Boot
  on. Display at 60 and 120 Hz, a USB-C dock monitor, Wi-Fi 6 (AX211), Bluetooth, sound and microphones (ALC274),
  YouTube, the Signature Keyboard and touchpad, sensors with auto-rotate ([#128](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/128)), s2idle with the ithc inputs
  excluded ([#129](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/129)) and the pen work. The cameras need a camera HAL for the IPU6 ([#19](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/19), [#130](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/130)). HDMI and DisplayPort
  audio can be picked since 20261209-2232, not confirmed ([#250](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/250)).
- **Surface Pro 9 cameras**: `kernel/patches/0020` to `0022` add the sensor ids (front OV5693 as `OVTI5693`, rear
  OV13858 as `OVTID858`), the GPIO type 0x08 power rail of its INT3472 and the OV13858's own power-up, after the
  linux-surface change ([#130](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/130)). The rear OV13858 streams cleanly. The front OV5693 streamed with a "Frame sync
  error" on every frame while its clock lane was gated. `0008` now gates the clock lane and keeps the bus in LP-11
  between packets (`0x4800` = `0x24`), not tested yet.
- **Surface Pro 9 IR camera** ([#228](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/228)): the Windows Hello camera is an ST VD55G0 (ACPI `SMO55F0`, I2C `0x60`, one
  CSI-2 lane on port 3, powered by `INT3472:01`), 640x600 mono with near infrared. `kernel/patches/0029` adds it to
  ipu-bridge (one lane, 402 MHz) and `kernel/build_vd55g0.sh` builds `vd55g0.ko` from our fork
  [mateusseiboth/vd55g0-linux-driver](https://github.com/mateusseiboth/vd55g0-linux-driver) (branch
  `surface-pro-9`, XCraftTM's patch plus a probe that waits for ipu-bridge's endpoint). It streams with its IR
  emitter since 20261209-1019, confirmed with Secure Boot on. It is a V4L2 device only and could serve a face unlock
  later.
- **Microsoft Surface Pro 7+**: the Bluetooth Type Cover touchpad works ([#354](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/354)). KernelSU boots since the IBT fix
  ([#494](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/494)).
- **Microsoft Surface Go 2**: hardware video works, the pen (with hover) and the touchpad work, and adaptive
  brightness follows the room's light ([#62](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/62), [#93](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/93)). Wi-Fi and sound were confirmed only with the reporter's own fixes.
  On 20261211-1911 the tablet woke up right after sleeping, and a second try hung on the firmware logo ([#270](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/270)). The
  IPU3 cameras did not work on 20261209, and the IPU3 support of 20261219-0922 is not tested here. The LTE modem
  connects since 20261209-2232 ([#238](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/238)).
- **Microsoft Surface Go 4**: install on the internal UFS storage works since 20261220-1618 ([#446](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/446)). Both cameras
  give a picture since 20261225-1604, softer than on Windows. Since 20261228-1403 video calls no longer flash green or
  freeze, and the rear picture is no longer upside down in portrait. On that build the front camera's colors are wrong
  and it gives no picture in a Facebook web call; the fix is a test patch, not confirmed. Rear autofocus is still open ([#558](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/558)).
  The microphone and sensor fixes are not confirmed. The taskbar was missing with the default boot entry
  ([#21](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/21), closed without more information).
- **Microsoft Surface Go 1 LTE**: auto-rotate works and LTE data works on 20261220-1618. Both cameras take photos,
  and the preview flickers while focusing. Bluetooth turned off and on in a loop, fixed in 20261225-1604, not
  confirmed. Twice it got stuck entering sleep and drained the battery, so use
  `su -c "setprop persist.vendor.pc.mem_sleep s2idle"` ([#460](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/460), [#623](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/623)).
- **Microsoft Surface Go (1st gen)**: YouTube plays with hardware video. Facebook and Instagram video uses hardware
  again since 20261224-2034, not confirmed ([#125](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/125)). Bluetooth turned off and on in a loop, fixed in 20261225-1604,
  not confirmed ([#556](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/556)).
- **Microsoft Surface Pro 3**: hardware video works since 20261224-0800, and Wi-Fi comes back after sleep since
  20261224-2034 ([#570](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/570)). Only the power button wakes the screen.
- **Microsoft Surface Laptop 7 for Business**: Wi-Fi, touch, video and the battery work on 20261225-1604. Fixes for
  the speakers, the SmartMic, the OV02C10 camera, the clickpad press and the saved brightness are in 20261226-1213,
  not confirmed ([#628](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/628), [#629](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/629)).
- **Microsoft Surface Laptop Go 2**: multi-touch, the hotkeys, the lid, sound and the camera work, and the battery
  lasts well. In Call of Duty Mobile the touch screen counts as an external controller.
- **MSI GF75 Thin 10SC**: random lockups and stuck YouTube are fixed by the Intel video fixes of 20261202-1346 ([#77](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/77)).
- **MSI Modern 15 F13MG**: the USB webcam works in Chromium. The Camera app finds it since 20261223-0927, not
  confirmed ([#476](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/476)).
- **Samsung Galaxy Book 12**: on 20261205-0826 the display, Wi-Fi, touch and pen worked. Speakers, Bluetooth,
  brightness, charging and cameras did not. Fixes for the first four are in 20261208, not confirmed ([#154](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/154)).
- **Samsung Chromebook 3**: MrChromebox UEFI Full ROM. The UI freezes and the sleep that never woke are fixed on
  20261223-0927. The speakers and Bluetooth audio work, the headphone jack is not detected ([#425](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/425), [#564](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/564)).
- **Samsung ATIV Book 8**: the picture broke after "preparing" when drawing on the AMD GPU. The fix is in
  20261208-1904, not confirmed ([#209](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/209)).
- **Tecno MEGABOOK K16**: clicks when sounds overlap, fix for the next update. A USB sound card plays clean. It
  wakes by itself after sleep because the fingerprint reader fails to resume ([#585](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/585), [#603](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/603)).
- **Toshiba Portégé Z20t-C**: the dock keyboard and touchpad work. Only the first of its two batteries was
  reported. Both are added up in the next update, not confirmed ([#557](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/557)).
- **Valve Steam Deck**: the stereo speakers, the headphones and the microphone work. Bluetooth after sleep and the
  accelerometer and gyroscope (in gamepad mode, hold Options) are not confirmed ([#283](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/283), [#434](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/434)). With "External
  display only" and a USB-C touch monitor the screen goes black in a loop on 20261224-2034 ([#580](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/580)).
- **Xiaomi Mi Pad 2** (Atom x5-Z8500, Cherry Trail, DSI panel only): the default entry froze while i915 loaded,
  only safe graphics booted. i915 powered every PHY during init, and powering PHY0, which has no port on this board,
  hangs the P-Unit. On Cherry Trail and Braswell, `kernel/patches/0099` leaves out of the init a PHY that the
  firmware left off and that no port of the VBT uses. Fixed in 20261225-1604, confirmed. Wi-Fi works. Bluetooth
  loads its firmware and finds LE devices, but a classic scan finds nothing, still open. The firmware download
  tries jsDelivr when raw.githubusercontent.com fails, the battery gauge loads at boot, and sound (speakers through
  the two TFA9890 amplifiers, headphones, microphones) comes with a machine driver, all in 20261228-1403, not
  confirmed ([#579](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/579)).
- **Desktop with the RX 5500 XT**: typing in windows left them blank until an update fixed it ([#282](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/282)).
- **Desktop with the A520M K V2**: our own test PC. The picture lagged on the HDMI monitor with two monitors
  connected. It sleeps (deep) and wakes up again by itself. YouTube, Steam (Flatpak) and the remote desktop server
  work.
- **Desktop with the B550M AORUS ELITE**: our own PC, one monitor on DisplayPort. Sound works on the ALC897 and over
  HDMI/DP, and so do Ethernet and a USB keyboard and mouse.
- **Desktop with a GTX 660**: the pointer, the 1680x1050 hang and screen recording are fixed. The session still
  restarts now and then because the Kepler GPU never goes idle on a context switch, fix in progress ([#340](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/340)).
- **Desktop with the ASRock A620M**: the desktop comes up since 20261219-0922. Chrome's GPU process kept crashing,
  fix in 20261220-1618, not confirmed. Use the normal boot entry ([#424](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/424)).
- **Desktop with the i5-10400 and RTX 3050**: Wi-Fi works installed and live. Drawing on the RTX 3050 while the
  monitor is on the Intel output froze the screen, fixed in 20261220-1157 ([#290](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/290)).
- **Desktop with the B460M DS3H**: with both HDMI cables the normal entry loses the signal, and it starts with
  `nouveau.modeset=0` (System updates > Startup menu > Kernel options).
  HDMI audio works only on the Intel output. No logs ([#437](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/437)).
- **Desktop with the i5-14600KF**: with Intel Speed Shift off in the BIOS it restarted in a loop, fixed in
  20261223-0927. Picking 1080p lost the signal at every start, fix in 20261224-2034, not confirmed ([#533](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/533)).
- **Desktop with the RX 570**: an install on an external SSD gave a black screen after GRUB, no logs. The pointer
  split in half, fix in 20261223-0927, not confirmed ([#504](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/504)).
- **Desktop with the P8H61-M LX3**: HDMI on the Radeon HD 5670 works since 20261223-0927. The GeForce GT 640 shows a
  pixelated picture, no logs ([#519](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/519)).
- **Desktop with the H610M K DDR4 and GT 730**: of the two monitors only the LG lights up, and it flickers at
  1366x768. The MSI on HDMI stays dark, logs being checked. Task Manager shows no GPU use on the GT 730. The next
  update adds NVIDIA reclocking and NVK for older cards as options ([#669](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/669)).
- **Desktop with the ROG Crosshair X870E Glacial**: boots with Secure Boot on, the Radeon graphics drive the monitor
  over USB4, and Wi-Fi and Ethernet work. Bluetooth on the MediaTek MT7927 did not turn on without its firmware. The
  download from ASUS's driver in 20261228-1403 still failed (Android's unzip refused ASUS's signed ZIP); the fix is a
  test patch and the next update, not confirmed ([#665](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/665)).
- **Desktop with the i5-3330 and Radeon HD 7000**: runs, nothing else reported ([#631](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/631)).
- **VMware**: works since 20261130-0804 with 3D acceleration on. Keep `vmmouse.present = "FALSE"` in the `.vmx`.
  The hdaudio sound is much better since 20261208-0310 ([#212](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/212)). On one VM the system sounds are very quiet after boot
  ([#607](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/607)). If Ethernet gets an address but no traffic, `settings put global captive_portal_mode 0` as root helps
  ([#443](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/443)). Since 20261228-1403 a video with a software decoder no longer crashes SurfaceFlinger.
  HEVC in Chrome can still stutter before it plays, and the VM froze a few times while the display waited on the GPU,
  still open ([#672](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/672), [#690](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/690)).
- **VirtualBox 7.2**: reaches the desktop with VMSVGA and 3D acceleration on ([#34](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/34)). In live mode give it 4 GB of RAM
  or more. Set the pointing device to "PS/2 Mouse". With 3D off it draws in software
  ([Software graphics](Hardware-Graphics-and-Video#software-graphics)), slowly.
- **Hyper-V** ([#202](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/202), Generation 1 and 2): `kernel/config.d/hyperv.config` builds in VMBus, the SCSI storage driver
  (the DVD of a Generation 2 VM is a VMBus SCSI disk, so `pc-init` finds the ISO), the network, keyboard and mouse
  drivers, the heartbeat/shutdown/time services, the memory balloon, vsock and `hyperv_drm`. The VM has no GPU, so it
  draws in software like safe graphics (see [Software graphics](Hardware-Graphics-and-Video#software-graphics)). Generation 2 also needs Secure
  Boot off or the "Microsoft UEFI Certificate Authority" template. A user installed it and the keyboard works. The
  mouse (`hid-hyperv`) is an absolute pointer without `BTN_TOUCH`, which Android dropped. Up to 20261228-1403 it
  was a touch screen (`touch/idc/QEMU_Tablet.idc`): clicks worked but no pointer showed, because `hyperv_drm` hides
  the host's pointer over the VM window and Android draws none for a touch screen. Now
  `touch/idc/HyperV_Mouse.idc` makes it an absolute mouse (`touch.absoluteMouse`, see "Hyper-V mouse" in
  [Hardware: Input, Sensors & Devices](Hardware-Input-Sensors-and-Devices#touchpads-touchscreens-and-tablet-mode)): Android draws its mouse pointer where the host's pointer is, right and middle
  click are mouse buttons, and the wheel scrolls. The pointer is confirmed on a test patch for 20261228-1403, the
  wheel not yet ([#594](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/594)).
- **QEMU/KVM**: our own test VM. Video can freeze the screen with virgl. Without KVM, or with a CPU model
  without SSE4.2, the kernel panics at the start of Android. `iso/run_vm.sh --tablet` or
  `--virtio-tablet` starts it with an absolute pointing device that works as a touch screen (not confirmed on
  another host yet) ([#169](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/169)).
- **Proxmox VE and QEMU without virgl** ([#358](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/358)): with the display set to "Standard VGA" (`bochs-drm`) or
  "VirtIO-GPU" (`virtio_gpu` without 3D) the system draws in software
  ([Software graphics](Hardware-Graphics-and-Video#software-graphics)). The disk on the default VirtIO SCSI controller boots since
  20261217-0910 (`SCSI_VIRTIO` is built in), and the reporter wrote that it works without issue. "VirtIO-GPU
  (virgl)" gives 3D where the host has a GPU.
- **TrueNAS VM**: boots. The VirtIO and e1000 cards got no address by DHCP. A static IP can be set since
  20261217-1600, outcome not stated ([#358](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/358)).
- USB webcams: on a PC with a Radeon (model not given), the preview, photos and video work in the camera app ([#15](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/15)).
  `camera/media_profiles_V1_0.xml` gives the USB webcams (cameras 100 to 107) a 480p profile at 640x480 and a 720p one
  at 1280x720, so webcams with only 16:9 sizes work in Google's desktop Camera too ([#502](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/502)). Cameras 0 to 3 get the same profiles: apps on the old camera API ask for the camera's index (0 for the first webcam), and without them `CamcorderProfile.get(0, QUALITY_LOW)` threw and Shopee's face check said the camera could not connect ([#691](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/691)).

</details>

To add or correct a device, open an issue with the model, the ISO and the logs (see
[Logs and panics](Boot-Logs-and-Debugging#logs-and-panics)).

## Tested hardware for desktops

A desktop is built from parts, so these lists show the motherboards, processors and graphics cards seen in the logs
and reports, with what came out of them. The names come from the kernel log (the DMI line for the board, `smpboot`
for the processor, the PCI ids and the bound driver for the GPU), or from the report when there is no log. Laptop
processors and GPUs are in the last two lists too. 🔧 marks a fix that is made but not confirmed on that PC yet. The
whole PC is in [Tested devices](#tested-devices).

Motherboards:

| Motherboard | Chipset | Processor | Result | Issues |
|---|---|---|---|---|
| ASRock A620M-HDV/M.2 | AMD A620 | Ryzen | Desktop since 20261219-0922 with a GeForce RTX 4060 | [#424](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/424) |
| ASUS P8H61-M LX3 | Intel H61 | i5-3450 | Boots with legacy BIOS. HDMI on a Radeon HD 5670 works, a GeForce GT 640 shows a pixelated picture | [#519](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/519) |
| ASUS ROG Crosshair X870E Glacial | AMD X870E | Ryzen 9 9950X3D | Boots with Secure Boot, Wi-Fi and Ethernet work. MT7927 Bluetooth 🔧 | [#665](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/665) |
| Gigabyte A520M K V2 | AMD A520 | Ryzen 5 5600G | Our test PC. Video, sound (ALC897) and Ethernet work, deep sleep wakes by itself | · |
| Gigabyte B460M DS3H | Intel B460 | i5-10400 | With two HDMI cables the normal entry loses the signal, `nouveau.modeset=0` starts | [#437](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/437) |
| Gigabyte B550M AORUS ELITE | AMD B550 | Ryzen 7 5800X | Our PC. Video, sound, Ethernet, sleep and Secure Boot work | · |
| Gigabyte H510M S2H V2 | Intel H510 | i5-10400 | Boots, the UHD 630 and a GeForce RTX 3050 draw | [#561](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/561) |
| Gigabyte H610M K DDR4 | Intel H610 | i5-12400F | Boots. With a GeForce GT 730 only one of two monitors lights up | [#669](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/669) |
| H81M-DGS (the DMI names no maker) | Intel H81 | i5-4440 | Boots. The GeForce GTX 660 session restarts now and then | [#340](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/340) |
| HP Z2 Mini G9 (board 895E) | · | i9-14900K | Boots, sound and Ethernet work. Froze after an S3 resume (RTX A2000) 🔧 | [#560](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/560) |
| MSI H81M-P33 | Intel H81 | Celeron G1840 | Boots, see the clicks inside app windows in the notes | [#452](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/452) |

Processors:

| Processor | Generation | PC | Result | Issues |
|---|---|---|---|---|
| Core 2 Duo P8600 | Core 2 (Penryn) | Apple MacBook Pro 7,1 | Does not boot, no SSE4.2 | · |
| Core i5 M 520 | 1st gen (Arrandale) | Dell Latitude E6410 | Boots | [#588](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/588) |
| Core i3-3217U, i5-3340M | 3rd gen (Ivy Bridge) | ASUS X550CC, Dell Latitude E6430 | Boots | [#454](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/454), [#593](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/593) |
| Core i5-3330, i5-3450 | 3rd gen (Ivy Bridge) | Desktops | Boot | [#519](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/519), [#631](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/631) |
| Core i5-4440, Celeron G1840 | 4th gen (Haswell) | Desktops | Boot | [#340](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/340), [#452](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/452) |
| Core i7-4720HQ | 4th gen (Haswell) | ASUS X550JF | Boots | [#664](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/664) |
| Core i7-6600U | 6th gen (Skylake) | Dell Latitude E5570 | Boots | [#606](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/606) |
| Pentium Gold 4415Y | 7th gen (Kaby Lake) | Surface Go, Surface Go 1 LTE | Boots | [#556](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/556), [#623](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/623) |
| Core i7-7700K | 7th gen (Kaby Lake) | Desktop | Boots | [#11](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/11), [#282](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/282) |
| Core i5-8250U | 8th gen (Kaby Lake R) | Surface Pro 6 | Boots | [#466](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/466) |
| Core i5-10400 | 10th gen (Comet Lake) | Desktops | Boots | [#437](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/437), [#561](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/561) |
| Core i5-1135G7, i9-11900H | 11th gen (Tiger Lake) | Lenovo IdeaPad Flex 5 14ITL05, ASUS Vivobook Pro 15 K6502HC | Boot | [#648](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/648), [#552](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/552) |
| Core i5-1235U | 12th gen (Alder Lake) | Lenovo ThinkBook 21DM | Boots | [#121](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/121) |
| Core i5-1240P | 12th gen (Alder Lake) | Acer TravelMate P414 | Boots | [#691](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/691) |
| Core i5-12400F | 12th gen (Alder Lake) | Desktop, H610M K DDR4 | Boots | [#669](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/669) |
| Core i3-1315U | 13th gen (Raptor Lake) | MSI Modern 15 F13MG | Boots | [#505](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/505) |
| Core i5-14600KF | 14th gen (Raptor Lake) | Desktop | Restarted in a loop with Intel Speed Shift off in the BIOS, fixed in 20261223-0927 | [#533](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/533) |
| Core i9-14900K | 14th gen (Raptor Lake) | HP Z2 Mini G9 | Boots | [#560](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/560) |
| Core Ultra 5 236V | Lunar Lake | Surface Laptop 7 for Business | Boots | [#562](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/562), [#576](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/576) |
| Core Ultra 7 265H | Arrow Lake-H | Lenovo ThinkPad P14s Gen 6 | Boots | [#661](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/661) |
| Celeron N3060 | Braswell | Samsung Chromebook 3 | Boots | [#563](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/563) |
| Atom x5-Z8500 | Cherry Trail | Xiaomi Mi Pad 2 | Boots since 20261225-1604 | [#579](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/579) |
| Celeron N4120 | Gemini Lake | Lenovo Chromebook 500e Gen 2 | Boots | [#514](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/514) |
| Celeron N5100 | Jasper Lake | Bmax Y11 Plus | Boots | [#531](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/531) |
| Intel N200 | Alder Lake-N | Surface Go 4 | Boots | [#558](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/558) |
| A10-7800B | Kaveri | Desktop | Boots | [#444](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/444) |
| PRO A4-4350B, A6-9220C | Stoney Ridge | Lenovo E41-25, Acer Chromebook Spin 311 | Boot | [#435](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/435), [#671](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/671) |
| Ryzen 5 3500U | Zen+ (Picasso) | Asus A412DA | Boots | [#420](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/420) |
| Ryzen 5 3500X | Zen 2 | Desktop | Boots | [#627](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/627) |
| Ryzen 7 4800H | Zen 2 (Renoir) | Huawei MateBook 14 KLVL-WXX9 | Boots | [#632](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/632) |
| AMD Custom APU 0405 | Zen 2 (Van Gogh) | Valve Steam Deck | Boots | [#580](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/580) |
| Ryzen 5 5600G, Ryzen 7 5800X | Zen 3 | Our desktops | Boot | · |
| Ryzen 5 5625U | Zen 3 (Barcelo) | Tecno MEGABOOK K16 | Boots | [#585](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/585) |
| Ryzen Z1 Extreme | Zen 4 (Phoenix) | ASUS ROG Ally X | Boots | [#644](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/644) |
| Ryzen 9 8940HX | Zen 4 | MECHREVO Jiaolong X6xR55xK-B2 | Boots | [#682](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/682) |
| Ryzen 9 9950X3D | Zen 5 | Desktop, ROG Crosshair X870E Glacial | Boots | [#665](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/665) |
| Ryzen Z2 Extreme | Zen 5 (Strix Point) | Lenovo Legion Go 2 | Boots | [#550](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/550), [#643](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/643) |
| Ryzen AI 7 445 | Zen 5 | Lenovo IdeaPad Slim 5 14AGP11 | Boots | [#650](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/650) |
| Ryzen AI Max+ 395 | Zen 5 (Strix Halo) | ASUS ROG Flow Z13 2025 | Boots | [#486](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/486) |

Graphics:

| GPU | Driver | PC | Result | Issues |
|---|---|---|---|---|
| Intel HD 4000 (`8086:0166`) | i915 | ASUS X550CC, Dell Latitude E6430 | Draws (OpenGL ES 3.0) | [#454](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/454), [#593](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/593) |
| Intel HD 4400 (`8086:0a16`) | i915 | Surface Pro 3 | Draws, hardware video works | [#559](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/559) |
| Intel HD 4600 (`8086:0416`) | i915 | ASUS X550JF | Draws. Unity games ran out of Vulkan memory, games draw with OpenGL ES 🔧 | [#664](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/664) |
| Intel HD 400 (`8086:22b1`) | i915 | Samsung Chromebook 3 | Draws | [#563](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/563) |
| Intel HD (Cherry Trail, `8086:22b0`) | i915 | Xiaomi Mi Pad 2 | Draws since 20261225-1604, it froze while i915 loaded | [#579](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/579) |
| Intel HD 520 (`8086:1916`) | i915 | Dell Latitude E5570 | Draws, games run | [#606](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/606) |
| Intel HD 615 (`8086:591e`) | i915 | Surface Go, Surface Go 1 LTE | Draws | [#556](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/556), [#623](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/623) |
| Intel UHD 600 (`8086:3185`) | i915 | Lenovo Chromebook 500e Gen 2 | Draws | [#514](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/514) |
| Intel UHD 620 (`8086:5917`) | i915 | Surface Pro 6 | Draws | [#466](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/466) |
| Intel UHD (Jasper Lake, `8086:4e61`) | i915 | Bmax Y11 Plus | Draws | [#531](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/531) |
| Intel UHD 630 (`8086:9bc8`) | i915 | Desktop, H510M S2H V2 | Draws | [#561](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/561) |
| Intel Iris Xe (Tiger Lake, `8086:9a49`) | i915 | Lenovo IdeaPad Flex 5 14ITL05 | Draws, the video glitches are gone | [#648](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/648) |
| Intel UHD (Tiger Lake GT1, `8086:9a60`) | i915 | ASUS Vivobook Pro 15 K6502HC | Draws | [#552](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/552) |
| Intel Iris Xe (Alder Lake, `8086:46a8`) | i915 | Lenovo ThinkBook 21DM | Draws | [#121](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/121) |
| Intel Graphics (Raptor Lake-U, `8086:a7a9`) | i915 | MSI Modern 15 F13MG | Draws. YouTube AV1 breaks into blocks for a moment with hardware decoding, open | [#472](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/472), [#505](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/505) |
| Intel Graphics (Alder Lake-N, `8086:46d0`) | i915 | Surface Go 4 | Draws | [#558](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/558) |
| Intel Graphics (Alder Lake-P, `8086:4626`) | i915 | Acer TravelMate P414 | Draws | [#691](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/691) |
| Intel Arc (Arrow Lake-H, `8086:7d51`) | i915 | Lenovo ThinkPad P14s Gen 6 | Draws. No longer goes black between 60 and 120 Hz since 20261228-1403 | [#661](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/661) |
| Intel Graphics (Lunar Lake, `8086:64a0`) | xe | Surface Laptop 7 for Business | Draws, hardware video works | [#562](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/562), [#576](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/576) |
| AMD Radeon HD 5670 | radeon | Desktop, P8H61-M LX3 | HDMI works since 20261223-0927 | [#519](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/519) |
| AMD Radeon HD 7000 series | · | Desktop, i5-3330 | Runs, nothing else reported | [#631](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/631) |
| AMD Radeon R4 and R5 (Stoney Ridge, `1002:98e4`) | amdgpu | Lenovo E41-25, Acer Chromebook Spin 311 | Draws | [#435](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/435), [#671](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/671) |
| AMD Radeon R7 (Kaveri) | amdgpu | Desktop, A10-7800B | Draws | [#444](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/444) |
| AMD Radeon (Topaz, `1002:6900`) | amdgpu | Dell Latitude E5570 | Loads, the Intel GPU draws | [#606](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/606) |
| AMD Radeon Vega 8 (Raven, `1002:15d8`) | amdgpu | Asus A412DA | Draws | [#420](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/420) |
| AMD Radeon (Renoir, `1002:1636`) | amdgpu | Huawei MateBook 14 KLVL-WXX9 | Draws | [#632](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/632) |
| AMD Radeon Vega (Ryzen 5 5600G) | amdgpu | Desktop, A520M K V2 | Draws, the HDMI monitor lagged with two monitors | · |
| AMD Radeon (Barcelo, `1002:15e7`) | amdgpu | Tecno MEGABOOK K16 | Draws | [#585](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/585) |
| AMD Custom GPU 0405 (Van Gogh, `1002:163f`) | amdgpu | Valve Steam Deck | Draws | [#580](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/580) |
| AMD Radeon RX 570 | amdgpu | Desktop | The pointer split in half 🔧 | [#504](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/504) |
| AMD Radeon RX 5500 XT | amdgpu | Desktop, i7-7700K | Draws | [#11](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/11), [#282](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/282) |
| AMD Radeon RX 7600 | amdgpu | Desktop, B550M AORUS ELITE | Draws, video works | · |
| AMD Radeon (Phoenix, `1002:15bf`) | amdgpu | ASUS ROG Ally X | Draws | [#644](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/644) |
| AMD Radeon 890M (Strix Point, `1002:150e`) | amdgpu | Lenovo Legion Go 2 | Draws. YouTube AV1 goes blurry with hardware decoding | [#643](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/643) |
| AMD Radeon 840M (`1002:1902`) | amdgpu | Lenovo IdeaPad Slim 5 14AGP11 | Draws | [#650](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/650) |
| AMD Radeon 8060S (Strix Halo, `1002:1586`) | amdgpu | ASUS ROG Flow Z13 2025 | Draws | [#486](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/486) |
| NVIDIA NVS 3100M (Tesla, `10de:0a6c`) | nouveau | Dell Latitude E6410 | Draws without Vulkan | [#588](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/588) |
| NVIDIA GeForce GT 640 | nouveau | Desktop, P8H61-M LX3 | Pixelated picture, no logs | [#519](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/519) |
| NVIDIA GeForce GTX 660 (Kepler GK106, `10de:11c0`) | nouveau | Desktop, H81M-DGS | Draws. The session restarts now and then, fix in progress | [#340](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/340) |
| NVIDIA GeForce GT 730 (Kepler GK107, `10de:0fc9`) | nouveau | Desktop, H610M K DDR4 | Draws on one of two monitors. Reclocking and NVK as options 🔧 | [#669](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/669) |
| NVIDIA GeForce RTX 2060 | nouveau | Desktop, Ryzen 5 3500X | Draws | [#627](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/627) |
| NVIDIA GeForce RTX 3050 (`10de:2584`) | nouveau | Desktop, H510M S2H V2 | Draws | [#561](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/561) |
| NVIDIA GeForce RTX 3060 | nouveau | Desktop, B460M DS3H | With two HDMI cables the normal entry loses the signal | [#437](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/437) |
| NVIDIA GeForce RTX 4060 | nouveau | Desktop, ASRock A620M-HDV/M.2 | Desktop since 20261219-0922 | [#424](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/424) |
| NVIDIA GeForce RTX 4060 Ti | nouveau | Desktop, i5-14600KF | 1080p lost the signal at every start 🔧 | [#533](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/533) |
| NVIDIA RTX A2000 12GB (GA106, `10de:2571`) | nouveau | HP Z2 Mini G9 | Draws. Froze after an S3 resume 🔧 | [#560](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/560) |
| NVIDIA GeForce RTX 5060 Laptop (Blackwell GB206, `10de:2d19`) | nouveau | MECHREVO Jiaolong X6xR55xK-B2 | No screen buffer in discrete GPU only mode 🔧 | [#682](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/682) |
| NVIDIA GeForce GT 720M, 930M and the GPUs of the Flex 5 14ITL05 and K6502HC | nouveau or none | ASUS X550CC, X550JF, Lenovo IdeaPad Flex 5 14ITL05, ASUS Vivobook Pro 15 K6502HC | Not used, the Intel GPU draws | [#454](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/454), [#664](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/664), [#648](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/648), [#552](https://github.com/mateusseiboth/android_device_pc_x86_64/issues/552) |
