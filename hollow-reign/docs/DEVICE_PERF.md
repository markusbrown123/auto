# Device performance: iPhone 17 Pro Max, 2026-11-29

**Status: incomplete.** The 10-minute measurement did not produce data, and the Godot remote debugger never
connected. The only device measurement so far is one 15-second Instruments sample taken during normal play. Treat
everything below as a first look, not a performance verdict.

## Setup
- Phone: iPhone 17 Pro Max (iPhone18,2, A19 Pro GPU), iOS 27.2.1, Developer Mode on, connected by USB.
- Mac: Godot 4.6.stable.official.89cea1439 at `/Applications/Godot.app`, iOS export templates 4.6.stable, Xcode 27.2 (27B52).
- Build: debug export (`--export-debug "iOS"`) of branch commit `5092fa8` plus the owner's uncommitted local changes
  (a staged `project.godot` and one knight texture `.import`). Signed with the existing preset values, which were not
  changed (the owner's own team, bundle `com.hollowreign.game`, automatic signing, the owner's development identity
  and team provisioning profile). Installed over the existing app at about 20:15 EST. Same bundle ID, so the save data was kept.
- `export_presets.cfg` had a leftover stash-merge conflict in the icon list only. It was resolved by keeping the
  repository's crown icon paths plus the owner's two lines (`targeted_device_family=2`, `min_ios_version="15.0"`). No
  signing line changed (checked by diff). Neither this file nor `project.godot` is committed.

## Commands run against the iPhone, in order
1. `devicectl list devices`, `device info details`, `device info apps`, `device info lockState` (read only).
2. `devicectl device install app` with the new debug `.ipa` (about 20:15).
3. Launches: `devicectl device process launch --terminate-existing com.hollowreign.game --remote-debug tcp://<mac>:6007
   -- <dev args>`, four times between about 20:16 and 20:18. Two used the Mac's Wi-Fi address and two its USB tunnel
   address. One of them had `--console` attached, and stopping that console session sent the game SIGTERM ("App
   terminated due to signal 15").
   **These launches are what made the game close and reopen on the phone.** Each `--terminate-existing` closes the
   running copy first. There were no launches after the owner asked to stop.
4. Read only: `device info processes`, `device info files` (app container and caches), and `device copy from` of the
   save files to `~/Desktop/hollow-reign-phone-saves-2026-11-29/` (a backup; nothing was written to the phone).
5. `xctrace record --device ... --all-processes` with the Activity Monitor template plus Thermal State, Core Animation
   Activity, GPU and Display. This attaches and does not launch: a 15 s probe (about 20:20) and a 10 min recording
   (20:21 to 20:32).
6. Read only: listing of the system crash logs, and a copy of `JetsamEvent-2026-11-29-202058.ips`.

## Crash or not
- **No Hollow Reign crash report** exists on the phone for 2026-11-29 (435 system crash log files searched).
- `JetsamEvent-2026-11-29-202058.ips` (20:20:58, a memory-pressure event): HollowReign (pid 11113) was the **largest
  process**, at a footprint of about 815 MiB (lifetime peak about 822 MiB), and it was *not* killed; it stayed active
  and frontmost. iOS reclaimed memory from small daemons instead (GSSCred, vm-compressor-thrashing; wirelessinsightsd,
  highwater). On an 8 GB device this is a warning sign worth watching: the game alone pushed the phone into memory
  pressure.

## Why the Godot remote debugger never connected
- A listener on the Mac (tcp 6007, speaking Godot's debugger protocol) was tested against the game running on the Mac
  and received monitor frames. The phone never connected, either over Wi-Fi or over the USB tunnel, although the
  phone answered pings over the tunnel.
- The dev arguments passed after `--` also had no visible effect on the phone: the `hollow_reign_dev_perf` save
  folder they create was never made. **Most likely cause:** command-line arguments given to `devicectl ... launch`
  never reach Godot's iOS app, so `--remote-debug` was never applied. Not ruled out: the iOS Local Network permission
  for the Wi-Fi address. No prompt was seen, but the phone was not watched.
- The editor's own route (Godot editor > one-click deploy / "Remote Debug" export option, which bakes the debugger
  address into the exported app) was not tried.

## Instruments, 15 s sample during play (about 20:20)
| Measure | Value |
|---|---|
| Frames displayed from the game | 942 in 15.8 s: **59.7 fps** average; median frame 16.67 ms; p95 16.67 ms; p99 16.67 ms |
| Hitches | 4 frames over 17.5 ms; 1 over 34 ms (a single 66.7 ms frame) |
| Memory (physical footprint) | 783 to 802 MiB, mean 797 MiB |
| CPU (game process) | mean 55%, peak 69% (of one core = 100%) |
| Thermal state | **Nominal** for the whole sample |
| Display | 1320 x 2868, presented direct to display |

What scene was on screen during the sample is not known (the owner was playing). Godot's own monitors (draw calls,
video memory) are not available from the device because the debugger never connected.

## The 10-minute recording
It ran from 20:21:10 to 20:32:42, but **saved no data**. The Mac's disk filled up (only about 700 MB free afterwards).
The trace file is 52 KB, an empty shell. The 15 s probe alone was 123 MB with the GPU instrument on, so a 10 min
trace needs several GB.

## Next steps
1. Free disk space on the Mac. The 2.6 GB export folder in the session's temporary folder can go; it is already
   installed.
2. Record 10 minutes again **attached** (`xctrace record --attach HollowReign` or `--all-processes`, no launch) while
   the owner plays. Use Activity Monitor + Thermal State + Display, without the GPU instrument (much smaller trace).
3. For Godot's monitors: export once from the Godot editor with the remote-debug address baked in (or use one-click
   deploy), rather than passing `--remote-debug` on launch.
4. Watch the memory: about 800 MiB in normal play, and the largest process during a system memory-pressure event.
