#!/user/bin/env python3
# syshealth.py
# A simple system health check script for macOS.
# This script checks disk usage, CPU usage, uptime, and basic system info.

import shutil
import platform
import subprocess

def print_header():
    print("=" * 30)
    print("System Health Check")
    print("=" * 30)

def check_disk():
    total, used, free = shutil.disk_usage("/")
    print("\n-- Disk Usage --")
    print(f"Disk Total: {total / (2**30):.1f} GB")
    print(f"Disk Used:  {used / (2**30):.1f} GB")
    print(f"Disk Free:  {free / (2**30):.1f} GB")

def check_cpu():
    result = subprocess.run(["top", "-l", "1", "-n", "0"], capture_output=True, text=True)
    for line in result.stdout.splitlines():
        if "CPU usage" in line:
            print("\n-- CPU Usage --")
            parts = line.strip().split(",")
            for part in parts:
                print(f"  {part.strip()}")

# def check_memory():
#     result = subprocess.run(["sysctl", "hw.memsize"], capture_output=True, text=True)
#     total_bytes = int(result.stdout.split(":")[1].strip())
#     total = total_bytes / (2**30)

#     result = subprocess.run(["vm_stat"], capture_output=True, text=True)
#     page_size = 4096
#     pages = {"free": 0, "speculative": 0, "inactive": 0, "wired": 0, "active": 0}

#     for line in result.stdout.splitlines():
#         for key in pages:
#             if f"Pages {key}" in line:
#                 pages[key] = int(line.split(":")[1].strip().strip("."))

#     available = (pages["free"] + pages["speculative"] + pages["inactive"]) * page_size / (2**30)
#     used = total - available

#     print("\n-- Memory Usage --")
#     print(f"  Total:     {total:.1f} GB")
#     print(f"  Used:      {used:.1f} GB")
#     print(f"  Available: {available:.1f} GB")

def check_uptime():
    result = subprocess.run(["uptime"], capture_output=True, text=True)
    print("\n-- Uptime --")
    print(f"  {result.stdout.strip()}")

def check_system():
    hostname = subprocess.run(["hostname"], capture_output=True, text=True)
    os_version = subprocess.run(["sw_vers", "-productVersion"], capture_output=True, text=True)
    chip = subprocess.run(["sysctl", "-n", "machdep.cpu.brand_string"], capture_output=True, text=True)

    print("\n-- System Info --")
    print(f"  Hostname:   {hostname.stdout.strip()}")
    print(f"  macOS:      {os_version.stdout.strip()}")
    print(f"  Chip:       {chip.stdout.strip()}")

print_header()
check_disk()
check_cpu()
#check_memory()
check_uptime()
check_system()