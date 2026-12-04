#!/usr/bin/env python3
"""Read-only hardware report for choosing a local coding model (Windows RTX laptop or Mac). Installs nothing, changes
nothing, and never touches a running render. Prints one JSON object; paste it into chat.

    python3 tools/local_llm_probe.py        (Windows: py tools\\local_llm_probe.py)
"""
import json, os, platform, shutil, subprocess

def run(*cmd):
    try:
        return subprocess.run(cmd, capture_output=True, text=True, timeout=20).stdout.strip()
    except (OSError, subprocess.SubprocessError):
        return ""

r = {"os": platform.system(), "machine": platform.machine(), "cpu_count": os.cpu_count()}
if r["os"] == "Darwin":
    r["ram_gb"] = round(int(run("sysctl", "-n", "hw.memsize") or 0) / 2**30, 1)
    r["chip"] = run("sysctl", "-n", "machdep.cpu.brand_string")
    vm = run("vm_stat")
    r["vm_stat_free_pages"] = next((l.split()[-1].strip(".") for l in vm.splitlines() if l.startswith("Pages free")), "")
elif r["os"] == "Windows":
    r["ram_bytes"] = run("powershell", "-NoProfile", "-Command",
                         "(Get-CimInstance Win32_ComputerSystem).TotalPhysicalMemory")
    r["ram_free_kb"] = run("powershell", "-NoProfile", "-Command",
                           "(Get-CimInstance Win32_OperatingSystem).FreePhysicalMemory")
else:
    r["meminfo"] = run("sh", "-c", "head -3 /proc/meminfo")
r["gpu"] = run("nvidia-smi", "--query-gpu=name,memory.total,memory.used,utilization.gpu", "--format=csv,noheader")
# (no process names or paths: results go to a public repository's queue branch; only a count of GPU programs)
r["gpu_programs"] = len([l for l in run("nvidia-smi", "--query-compute-apps=pid", "--format=csv,noheader").splitlines() if l.strip()])
du = shutil.disk_usage(os.path.expanduser("~"))
r["disk_free_gb"] = round(du.free / 2**30, 1)
r["ollama"] = run("ollama", "--version") or "not installed"
r["ollama_models"] = run("ollama", "list") if r["ollama"] != "not installed" else ""
r["godot_or_render_running"] = run("sh", "-c", "ps -A -o comm | grep -i -E 'godot|ffmpeg|blender' | sort -u") \
    if r["os"] != "Windows" else run("tasklist", "/FI", "IMAGENAME eq Godot*")
print(json.dumps(r, indent=1))
