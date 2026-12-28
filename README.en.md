<div align="center">

![Redline Automotive Overhaul](images/1-banner.jpg)

# Redline Automotive Overhaul

**Your build finally sounds like your build.**<br>
Engine sound, turbo, supercharger, exhaust pops, flames and downshifts for GTA VI story mode. Tuned against real vehicles and driven by the parts on your car.

**149 engine profiles** · **8 electric and hybrid profiles** · **7,597 sounds** · **20 switches** · **7 volume levels**

[**Redline Manager for Windows**](https://github.com/ywsav/redline-suite/releases/download/v1.0.9/Redline-Manager-1.0.4.exe) · [**Download Redline 1.0.9 · Full install**](https://github.com/ywsav/redline-suite/releases/download/v1.0.9/Redline-1.0.9-FULL.zip) · [**Update from complete 1.0.8**](https://github.com/ywsav/redline-suite/releases/download/v1.0.9/Redline-1.0.9-UPDATE-from-1.0.8.zip) · [**Watch the showcase**](https://youtu.be/r12GhWq3ho4) · [**Join the Discord**](https://discord.gg/Pkmt8JjHfd) · [Install](#install) · [Quick fixes](#quick-fixes) · [What each part does](#what-each-part-does) · [How to set it off](#how-to-set-it-off) · [Car list](#engine-profiles)

</div>

**New to Redline?** Use the Manager or the full install. No earlier version is needed.

## New in 1.0.9

- **Annis Elegy (R34):** one engine sound from idle to full throttle, lift-off and downshifts, on every exhaust. It uses edited recordings by OFLU. It is not a verified stock RB26 recording.
- **Volume controls:** one master level plus six more for engine and starts, player pops, turbo spool, supercharger, blow-off and flutter, and downshift blips. GTA's own audio is not affected.
- **Exhaust glow and smoke** now follow the exhaust tips instead of floating behind the car. Each has its own switch. Both need **Exhaust flames** turned on.
- **Redline Manager 1.0.4** installs, updates and repairs 1.0.9, keeps your settings and can reset the volume levels. It now checks for updates when it opens.

## Engine Audio Rework, Part 1 (from 1.0.8)

Eleven cars have new engine audio, from idle through full throttle, shifts and lift-off. Try them stock and upgraded, then tell us which ones to keep and which still need work.

### Start with these five

| In game | Counterpart and class | Primary audio source | Redline tuning |
|---|---|---|---|
| Gauntlet Hellfire | Challenger Demon, muscle | Modified Forza RST / Sash | **Redline-tuned** blower mix and exhaust-specific engine selection |
| Sugoi | Civic Type R, hot hatch | Modified No Hesi FL5 Adro K20C1 | **Redline-tuned** light throttle with Forza RST FK8 at high RPM |
| Tailgater S | Audi RS3, sports sedan | Modified Forza RST EA855 | **Redline-tuned** five-cylinder RPM bands, startup and cabin balance |
| APOC (zion2) | BMW M6, coupe | Modified No Hesi E60 M5 S85 | **Redline-tuned** V10 pull with Forza Sash S85 idle support |
| Dubsta | Mercedes-AMG G63, SUV | Modified Forza RST M177 | **Redline-tuned** V8 blend with Forza Sash support |

### Try these six experimental profiles

| In game | Counterpart and class | Primary audio source | Redline tuning |
|---|---|---|---|
| Tempesta | Huracán, V10 supercar | Modified Forza Horizon 6 RST | **Redline-tuned** idle, V10 rev range and lift transitions |
| Vitello | Aventador SVJ, V12 supercar | Modified No Hesi SVJ 63 | **Redline-tuned** partial throttle, V12 pull and coast blend |
| Comet S2 | Porsche 992 GT3 RS, sports car | Modified No Hesi GT3 RS | **Redline-tuned** cabin and exterior takes with window transitions |
| Dominator GT | Mustang GT, muscle | Modified No Hesi Terminator and GTD | **Redline-tuned** acceleration blended with Forza RST Coyote idle and coast |
| Itali RSX | Ferrari SF90, supercar | Modified Forza RST | **Redline-tuned** load transitions and shift recovery |
| Vigero ZX | Camaro ZL1, muscle | Modified Dark Horse Camaro / GM, with a No Hesi layer | **Redline-tuned** pull, stage 3–4 cam idle and Demon-inspired blower response |

The six experimental cars are included in the same download. They're the ones we especially want feedback on before expanding the rebuild. The engine names describe our sound targets. We used related donor engines where appropriate. Other vehicles keep their previous engine profiles.

## Built on real numbers

- **1,000+ recordings of real vehicles measured.** More than 270 of them shaped the final sounds.
- **From single-cylinders to a W16.** Cylinder layout and firing pattern are modeled. A cross-plane V8, a flat-six and an inline-four do not fire the same way, so they are not built the same way.
- **Start-ups, idles and shifts are matched too,** not only the sound at full throttle.
- **It reacts to your driving.** Revs, throttle, exhaust heat, gear changes and camera view all change what you hear.
- **It reacts to your build.** Fit a part and the car sounds different.

![Built on real numbers](images/9-real-numbers.jpg)

## What it does

| | |
|---|---|
| **Engine sound** | A profile for each supported car, with its own start-up, idle, pull and lift-off. Muffled in the cabin, open outside. |
| **Turbo** | Spool, whistle, blow-off and lift-off flutter. |
| **Supercharger** | Mechanical blower whine that climbs with the revs. |
| **Exhaust** | Pops and bursts on lift-off, shifts and the rev limiter, with flames out of the tips. Four-cylinders, sixes and V8s each have their own pop. |
| **Launch pops** | Rapid fire while you hold the handbrake and rev. |
| **Downshifts** | Optional rev-match blips as the car drops gears. Off by default. Turn them on in the menu. |
| **Traffic** | Cars around you with the right exhaust pop too. |

![Side view of a launch flame](images/2-flames-side.jpg)

## What each part does

Redline reads the parts fitted to your car. Change the build and the sound changes with it.

| Part | What it changes |
|---|---|
| **Top exhaust** | Enables pops and flames, plus rev-match blips on supported vehicles. **Without it, none of these happen.** |
| **Other exhausts** | Change the engine tone on many cars. |
| **Engine upgrade** | Sets how hard the exhaust hits and how big the flames get. |
| **Turbo** | Adds spool, whistle, blow-off and flutter. |
| **Supercharger or hood blower** | Adds blower whine. |

### Engine upgrade levels

| Level | Pop strength | Flames | Rev limiter |
|---|---|---|---|
| Stock | 55% | Small | Single pops |
| 1 | 65% | Small | Single pops |
| 2 | 80% | **Big flames start** | **Full bursts** |
| 3 | 90% | Bigger | Full bursts |
| 4 | 100% | **Biggest** | Full bursts |

> **For the full experience:** top exhaust + engine level 4 + a turbo or supercharger.

![Engine bay with the hood open](images/4-engine-bay.jpg)

## How to set it off

Fit the **top exhaust** first. Flutter only needs a turbo.

| You want | Do this |
|---|---|
| **Pops** | Rev high, then lift off the gas. |
| **Launch pops** | Stop, hold the handbrake and rev. |
| **The big flame** | Engine level 2 or higher. Drive hard for a few seconds, then lift off fully. |
| **Limiter bursts** | Hold the gas at the rev limiter. |
| **Rev-match blip** | Turn on **Downshift rev-match blips** in the menu, then slow down from speed and let the car drop a gear. |
| **Turbo flutter** | Build boost, then lift off. |

The handbrake is **Space** on keyboard, or **A** / **Cross** on a controller. Pops are spaced out on purpose, so not every lift will fire one.

![Black G35 from the back, idling](images/6-g35.jpg)

## Install

[**Download Redline Manager 1.0.4 for Windows x64**](https://github.com/ywsav/redline-suite/releases/download/v1.0.9/Redline-Manager-1.0.4.exe) (optional, unsigned, needs .NET Framework 4.8). It downloads Redline from this repository, checks every file, makes a backup first and keeps your settings. Install VISE separately. Managers 1.0.0 and 1.0.1 do not work with this version.

Manager 1.0.4 checks for updates when it opens. Older Managers cannot, so download 1.0.4 once by hand. When a new Manager is out, close the game, pick your build and click **Update & restart**. Keep the Manager in a normal folder on your PC, such as Downloads or Documents, so it can replace itself. Already on Redline 1.0.9? There is nothing to reinstall.

### Manual downloads

[**Download Redline 1.0.9 · Full install**](https://github.com/ywsav/redline-suite/releases/download/v1.0.9/Redline-1.0.9-FULL.zip) (758 MB) for a new install, an older version, missing sounds or if you are not sure. It includes every earlier update.

[**Update from complete 1.0.8**](https://github.com/ywsav/redline-suite/releases/download/v1.0.9/Redline-1.0.9-UPDATE-from-1.0.8.zip) (6.3 MB) only over a complete 1.0.8. It leaves Spool.ini alone.

**Choose one.** GTA VI build 1.0.2.1 in offline story mode and VISE are required separately. The automatic GitHub source code archives do not include the sound libraries.

### Steps

1. Close the game and back up your current Redline files.
2. Find the runner folder with your newest vise.log. For LMB this is usually the bin folder.
3. Use the Manager and pick that folder, or copy the scripts and plugins folders from the ZIP into it. Merge the folders and replace old Redline files. Keep your own plugins/Spool.ini if you changed it.
4. Start the game and open **Pause > VISE Plugins > Redline Suite**. Resume the game to save your choices.
5. Check the fresh vise.log for **Suite 1.0.9 ready**.

## What else changed in 1.0.8

- **Exhaust heat:** tips glow with sustained revs, launch holds, wheelspin and hard driving, then cool down.
- **Smoke:** a new effect replaces the one behind the repeating hiss on the Demon.
- **Turbo releases** need built-up boost and a lift or a moving shift. Sitting on the limiter no longer sets them off.
- **Extras, less tested:** crowd reactions to tuned cars, fitted flame colors and nitrous effects.
- Handling and shift timing are unchanged.

Older changes are listed on the [releases page](https://github.com/ywsav/redline-suite/releases).

## Compatibility and known issues

- **Tested:** the Elegy with its street exhaust on VIctory Bogdy 3.2.0 Deluxe with VISE 1.2.0. The scripts were a pre-release copy that differs only in its version label.
- **Still needs your feedback:** the Elegy's other exhausts, VODKA RDNA, the volume balance, glow and smoke placement on other cars, and FPS. Regular VODKA, LMB and other runners are untested.
- Some LMB players still hear distorted engine sound. This update does not claim to fix that.
- The VISE Plugins list may ignore a controller. Use the arrow keys, Enter and Esc there.
- With side pipes on the Phoenix, a flame can still come out of the rear.
- This is a Windows release. There is no native Linux version.

## The menu

Open **Pause > VISE Plugins > Redline Suite** or **VISE > Extensions & Custom Menus > Redline Suite**. Both routes use the same saved choices. The pause route works without pressing Insert.

On some controllers the shared VISE Plugins list may ignore movement, Select or Back. Use the arrow keys, Enter and Esc in that list. Inside Redline Suite use the D-pad or left stick to move, Cross/A to select and Circle/B to go back. Resume the game to save changes.

Downshift rev-match blips and EV intake sound default to off. Auto mode can hold overlapping effects when KZIOX is detected. Both menus preserve your choices.

| Exhaust | Drivetrain | Forced induction |
|---|---|---|
| Launch control pops | Downshift rev-match blips | Turbo whistle and spool |
| Lift-off pops and anti-lag | Engine running sound | Blow-off valve |
| Shift pops | Engine starts | Turbo flutter |
| Rev limiter pops | Lift and shift accents | Supercharger whine |
| Exhaust burble | Electric motors | |
| Exhaust flames | EV intake sound | |
| Exhaust heat glow | | |
| Exhaust smoke | | |
| Big flames | | |
| Traffic pops | | |

There is also one switch for the whole mod, and **Restore defaults**.

## Volume controls

Open **Pause > VISE Plugins > Redline Suite** and use Left and Right to change a level in 10% steps. Select puts that level back to 100%. In VISE Extensions, select the level to step through the percentages. Resume the game to hear the change.

Car too loud? Start with **Engine and starts at 80%**. Downshift blips must be turned on before you can hear them.

![Blue convertible parked at night](images/5-carrera.jpg)

## Engine profiles

Each profile is modeled on a real engine. Most are built from measurements of real vehicles. The 11 cars reworked in 1.0.8 and the Annis Elegy use edited recordings, credited under [Sound credits](#sound-credits). This mod is not connected to any car maker.

<details>
<summary><b>See all 149</b></summary>

300C 5.7 · 442 400 · 718 Cayman S · A7 55 TFSI · Accord J35 · AE86 4A-GE · Aristo V300 · Aventador SV · Baja 1600 · Bronco 2.7 · Bronco 302 · Buggy 1600 · C10 350 · C20 454 · C7 Stingray · C8 · California 4.3 · Camry 3.0 1MZ-FE · Caravan 3.6 · Carrera 3.2 · Carrera S · Challenger 440 · Charger 392 · Charger RT 5.7 · Chevelle 350 · Civic Type R · Comet 170 · Continental 430 · Continental GT W12 · Cougar 289 · Crew Chief 3.6 · Crown Victoria 272 · Crown Victoria 4.6 · Crown Victoria 98 · CRX Si 1.5 · CTS-V · Cullinan · Cummins 5.9 CR · Cummins 6.7 · Dawn V12 · Daytona Coupe 289 · Demon · Deuce flathead · Diablo 5.7 · Divo W16 · Durango 5.9 · Durango SRT 392 · E63 AMG W212 · E63 S · Eclipse GS-T · Eclipse GT 6G75 · Econoline 5.4 · El Camino 350 · Eldorado 390 · Eldorado 425 · Escalade ESV · Expedition 3.5 · Explorer Sport 3.5 · Explorer XLT 4.0 · Express 5.7 · Express 6.0 · F100 Y-block 272 · F150 Raptor 3.5 · F250 390 FE · F250 6.7 · F512 M · F650 6.7 · Firebird 400 · Fleetwood HT4100 · FR36 · G63 AMG · GLS 550 · H1 6.2 diesel · Hilux 22R · Huracan · Impala 305 · Impala SS LT1 · IS300 2JZ-GE · Javelin 401 · Jetta 1.4 TSI · K10 350 · Kingswood 400 · M2 · M3 E30 S14 · M6 S85 · Macan Turbo 2.9 · Malibu 305 · Mark VIII 4.6 · Maxi 360 · McLaren Senna · Mercury flathead · Mustang 289 · Mustang Baja 289 · Mustang GT · Mustang GT S197 · Navigator L · Ninja ZX10R · Nova 350 · Panigale V4 · Patrol TB42 · Power Stroke 6.7 · Q45 VK45DE · R nineT boxer · R32 GT-R · Ram 1500 HEMI · Ram 5.9 · Ram 5.9 12V · Ranchero 351C · Range Rover P530 · Range Rover Sport 5.0 · Ranger 2.3 · Raptor 700 · RAV4 2.5 · RC F · Reatta 3800 · Regal 2.0T · Riviera 425 · Road King 107 · RS3 · RS5 · S10 2.8 · Scrambler 258 · Seville STS 4.6 · SF90 Stradale · Silverado 5.3 · Skylark 3300 · Sonic 1.4T · Southwind 454 · Sport Trac 4.6 · Sting Ray 327 · Stratus 2.7 · Suburban 5.3 · Suburban LTZ · SVT Cobra R · Taurus 3.5 · Tradesman 318 · Trans Am 305 · Transit 3.5 EB · Transit 3.7 · Tundra 5.7 · Urus · Viper · WR450F · Wrangler JK · X5 M · XE SV Project 8 · YZ450F · Zerouno V10 · ZL1

</details>

## Quick fixes
| Problem | Try this |
|---|---|
| Most cars have no custom sound | Install Redline-1.0.9-FULL.zip directly in your active runner folder. |
| Redline is not in the menu | Check that `Redline.luau` is directly inside `scripts`, with no extra folder around it, and that you copied into the runner you actually play on. |
| A Redline window is stuck on screen, or Insert crashes the game | Replace the old Redline files and use the pause menu route. |
| The controller does nothing in the VISE Plugins list | Use the arrow keys, Enter and Esc there. Use the D-pad or left stick inside Redline Suite. |
| Settings did not save | Resume the game after changing them. |
| No pops or flames | Fit the **top exhaust**, the last one in the shop's list. Big flames also need engine level 2 or higher. |
| No downshift blips | They are now off by default. Turn on **Downshift rev-match blips** in the menu. |
| Doubled or messy sound | Check for duplicate installs. Try Share if you have another exhaust mod. LMB distortion is still under investigation. |
| An older release still loads | Check the first line of vise.log for the active runner folder. Replace both Redline folders there. |

### Reporting a bug

If engine audio sounds distorted, compare the same car with **Engine running sound** off and on. Redact personal paths from your log. Post it on [Discord](https://discord.gg/Pkmt8JjHfd) with your runner and its version, your VISE version, the car and its parts, and `vise.log`. **Copy `vise.log` before you start the game again**, because each launch replaces it. A short clip helps for sound problems.

### Good to know

- 1.0.9 was tested on VIctory Bogdy 3.2.0 Deluxe with VISE 1.2.0. Other runners are untested on this version.
- **Back up first.** Keep a copy of your older Redline files so you can put them back.
- **Known issue:** with side pipes on the Phoenix, a big flame can still come out of the rear.

## Questions

**Nothing pops.** Fit the last exhaust in the shop's list for your car. Lower ones do not pop.

**My car should be turbocharged from the factory, but I hear no turbo.** Fit a turbo part, or open `plugins\Spool.ini` and set `FactoryCars = 1`.

**I only want part of it.** Turn the rest off in the menu.

**Does it change speed or handling?** No. Sound and exhaust effects only.

**Will it cost FPS?** It is built to be light, but it is not free. Flames shrink by themselves if they slow the game down.

**How do I remove it?** Close the game, then delete these:
- `scripts\Redline.luau`, `scripts\EngineTone.luau`, `scripts\Overrun.luau`
- `scripts\EngineToneAudio` and `scripts\OverrunAudio`
- `plugins\EngineToneMotion.asi`, `plugins\Spool.asi`, `plugins\Spool.ini`

## Join the Discord

**https://discord.gg/Pkmt8JjHfd**

Get help, report bugs, request cars and see what's coming next for Redline and my other mods.

## Sound credits

The recordings behind these 12 cars belong to their creators, not to Redline. They are used with permission. Redline edits, blends and tunes them for GTA VI.

- **OFLU**, GK Spec R34 car bank: Annis Elegy
- **RevoluSound Team (RST)**, FH6 sound pack: Gauntlet Hellfire, Tailgater S, Tempesta, Itali RSX and Dubsta, with parts of Sugoi and Dominator GT
- **Sash**, FH6 sound pack: Gauntlet Hellfire's second exhaust, with parts of APOC and Dubsta
- **No Hesi**: Vitello, Comet S2, APOC, Sugoi and Dominator GT, with a supporting layer on the Vigero ZX
- **Camaro sound pack creators** (Dark Horse and GM): Vigero ZX

Please get their original sounds from them. Redline's license does not cover these recordings.

## Credits and license

**Made by ywsav (Aries).** Copyright (c) 2026, all rights reserved. Free to play with and free to show in videos with credit. Do not reupload it, reuse its files or publish edited versions without permission. See [LICENSE](LICENSE).

Made with the help of AI tools, including the base engine sound of most cars. `SHA256SUMS.txt` lists the fingerprint of every file in the official zip. If an unchanged file differs, download a fresh copy.

Not affiliated with Rockstar Games or Take-Two Interactive. No game files are included.

<!-- portwatch-verify-5r1iatarbh3b -->
