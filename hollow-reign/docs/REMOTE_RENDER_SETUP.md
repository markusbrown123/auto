# Render workers on your own computers

Your RTX 5070 laptop and M5 Pro MacBook render the game's verification videos and screenshots instead of the cloud's
software renderer. Claude (in the cloud) queues each job; a small worker program on each computer picks it up, renders
it with the same Godot 4.6 build, Mobile renderer, resolution and 30 fps, and sends the result back through GitHub.

- The workers use their own copy of the repository (`hr-worker/auto`), not `~/Developer/auto`. Your own checkout and the
  development branch are never touched.
- Jobs and results travel on a separate branch, `hr-render-queue`, so there are no merge conflicts.
- Nothing is installed beyond Git, Python, FFmpeg and Godot 4.6. Nothing here spends credits.

## Windows gaming laptop (RTX 5070): the main render machine
1. **Power.** Plug it in. Settings → System → Power: "When plugged in, put my device to sleep after" → **Never**.
   Update the NVIDIA driver (GeForce Experience / NVIDIA app → Drivers).
2. **Tools.** Open **PowerShell** and paste these three lines, then close PowerShell and open a new one:
   ```
   winget install --id Git.Git -e
   winget install --id Python.Python.3.12 -e
   winget install --id Gyan.FFmpeg -e
   ```
3. **Godot 4.6-stable.** From https://godotengine.org/download/archive/4.6-stable/ download **Windows 64-bit (standard,
   not .NET)**. Unzip it to `C:\Godot`. You should have `C:\Godot\Godot_v4.6-stable_win64_console.exe`.
4. **The repository.** In the new PowerShell (a GitHub sign-in window opens the first time: sign in as yourself):
   ```
   git config --global user.name "Hollow Reign worker"
   git config --global user.email "you@example.com"
   git clone --filter=blob:none -b claude/hollow-reign-game-dev-srhrwr https://github.com/markusbrown123/auto.git $HOME\hr-worker\auto
   ```
   (Use your own GitHub email in the second line.)
5. **Benchmark** (about 1-3 minutes; a game window opens and plays a 30-second duel by itself):
   ```
   py $HOME\hr-worker\auto\hollow-reign\tools\hr_worker.py --name rtx --godot C:\Godot\Godot_v4.6-stable_win64_console.exe --bench
   ```
   The first run also imports the project, which takes several minutes once.
6. **Leave it running.** Start the worker and leave the window open overnight:
   ```
   py $HOME\hr-worker\auto\hollow-reign\tools\hr_worker.py --name rtx --godot C:\Godot\Godot_v4.6-stable_win64_console.exe
   ```
   A game window appears for each job; leave it alone (minimising it is fine). Ctrl+C stops the worker.

## MacBook Pro (M5 Pro): second render machine, Metal check, audio, iPhone builds
1. **Power.** Plug it in. Leave the lid open (or use an external display).
2. **Tools.** In **Terminal**: `git --version` (if it asks to install the command-line tools, accept). FFmpeg: if you have
   Homebrew, `brew install ffmpeg`; if not, first install Homebrew with the one-line command on https://brew.sh, then
   `brew install ffmpeg`.
3. **Godot 4.6-stable.** Check the one you export with:
   `/Applications/Godot.app/Contents/MacOS/Godot --version` should print `4.6.stable...`. If not, download **macOS
   (universal)** 4.6-stable from https://godotengine.org/download/archive/4.6-stable/ and put it in Applications.
4. **The repository** (a separate copy from `~/Developer/auto`):
   ```
   git clone --filter=blob:none -b claude/hollow-reign-game-dev-srhrwr https://github.com/markusbrown123/auto.git ~/hr-worker/auto
   ```
5. **Benchmark:**
   ```
   python3 ~/hr-worker/auto/hollow-reign/tools/hr_worker.py --name m5 --godot /Applications/Godot.app/Contents/MacOS/Godot --bench
   ```
6. **Leave it running** (`caffeinate` keeps the Mac awake while the worker runs):
   ```
   caffeinate -dimsu python3 ~/hr-worker/auto/hollow-reign/tools/hr_worker.py --name m5 --godot /Applications/Godot.app/Contents/MacOS/Godot
   ```

## What happens next
- After the benchmarks, Claude compares the cloud, the RTX laptop and the Mac on the same 30-second clip and sends the
  numbers.
- From then on Claude queues renders and screenshots for whichever machine is free (both can work at once on different
  jobs), reviews what comes back, and keeps coding in the cloud meanwhile.
- The worker updates itself: each job checks out the latest game code, so you never need to pull by hand.
- If a window shows an error, copy the last lines to Claude. To stop: Ctrl+C. To resume: run step 6 again.

## The Mac in this Claude session (Remote Control): iPhone builds and on-device measurement
This session can attach ONE computer, and stays tied to it: that is the Mac (it has Xcode and the iPhone). The RTX
laptop works through the queue above instead.
1. On the Mac, update the Claude app (menu bar: Claude → Check for Updates…), then quit and reopen it.
2. Claude app → Settings → Claude Code → Remote Control: turn it on and make sure the folder `~/Developer/auto` (shown as
   "auto") is in the list. Leave the app open, the Mac plugged in and awake.
3. Tell Claude "Mac ready". Claude asks to attach that folder; approve the request on the Mac.
4. Connect the iPhone 17 Pro Max by cable once (trust the computer), Developer Mode on (Settings → Privacy & Security).
What Claude then does on the Mac: checks Godot 4.6 and its export templates and Xcode; builds and installs the game on
the iPhone with your existing signing settings (never changed); measures frame rate, frame time, memory and heat over a
10-minute run (Godot's remote monitors and Xcode Instruments); renders Metal stills. Before any change to
`~/Developer/auto` (a pull, a file), Claude asks you.

If the folder still shows as unavailable after the update: use a local Claude Code session instead. In Terminal,
`cd ~/Developer/auto && claude` (install first with `curl -fsSL https://claude.ai/install.sh | bash` if needed), and
give it docs/IPHONE_BUILD_3.md. It works from the same GitHub branch; results come back as commits or as a pasted
summary.

## Who does what (so nothing collides with development)
- Cloud (this session and its agents): code, headless checks and tests, the headless camera audit, reviews.
- RTX laptop (worker): verification films and stills, before/after graphics captures, light baking experiments.
- Mac (attached): iPhone builds, on-device performance, Metal captures.
- Workers use their own copy (`hr-worker/auto`) and the `hr-render-queue` branch; your `~/Developer/auto` and the
  development branch are only touched by Claude's own commits, with your approval on the Mac.
