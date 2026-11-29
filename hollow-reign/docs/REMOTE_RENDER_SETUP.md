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

## Optional: let Claude reach the Mac directly
The Claude app on the Mac lists your folders for Remote Control, but this cloud session cannot use them (usually the
Claude app needs updating). After updating the app, Claude can run the iPhone build checks on the Mac directly. This is
not needed for rendering.
