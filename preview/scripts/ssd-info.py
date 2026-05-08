#!/usr/bin/env python3
# ssd-health-rich.py

import subprocess
import re
import sys
from rich.console import Console
from rich.table import Table
from rich.progress import Progress, BarColumn, TextColumn
from rich.panel import Panel

console = Console()

# ------------------------------
# Helpers
# ------------------------------

def run(cmd):
    return subprocess.check_output(cmd, text=True)

def extract(pattern, text, default="N/A"):
    m = re.search(pattern, text, re.MULTILINE)
    return m.group(1).strip() if m else default

def get_disks():
    disks = []
    try:
        fdisk_output = run(["fdisk", "-l"])
    except subprocess.CalledProcessError:
        console.print("[red]fdisk konnte nicht ausgeführt werden[/red]")
        return disks
    for line in fdisk_output.splitlines():
        if line.startswith("Disk /dev/"):
            device = line.split()[1].rstrip(":")
            disks.append(device)
    return disks

def color_percent(value):
    try:
        v = int(value)
        if v < 20:
            return f"[green]{v}%[/green]"
        elif v < 60:
            return f"[yellow]{v}%[/yellow]"
        else:
            return f"[red]{v}%[/red]"
    except:
        return value

def human_bytes(s):
    try:
        # NVMe: [16.7 TB]
        m = re.search(r"\[(.*?)\]", s)
        return m.group(1) if m else s
    except:
        return s

# ------------------------------
# Analyze
# ------------------------------

def analyze(device):
    try:
        data = run(["smartctl", "-a", device])
    except subprocess.CalledProcessError:
        console.print(f"[red]{device}: SMART nicht verfügbar[/red]")
        return

    # Extract relevant fields
    model = extract(r"Model Number:\s+(.*)", data)
    capacity = extract(r"Total NVM Capacity:\s+(.*)", data)
    if capacity == "N/A":
        capacity = extract(r"User Capacity:\s+(.*)", data)
    used = extract(r"Namespace 1 Utilization:\s+(.*)", data)

    overall = extract(r"SMART overall-health self-assessment test result:\s+(.*)", data)
    temp = extract(r"Temperature:\s+(\d+)", data)
    wear = extract(r"Percentage Used:\s+(\d+)", data)
    spare = extract(r"Available Spare:\s+(\d+)", data)

    read = human_bytes(extract(r"Data Units Read:\s+(.*)", data))
    written = human_bytes(extract(r"Data Units Written:\s+(.*)", data))

    errors = extract(r"Media and Data Integrity Errors:\s+(\d+)", data)
    log_entries = extract(r"Error Information Log Entries:\s+(\d+)", data)
    unsafe = extract(r"Unsafe Shutdowns:\s+(\d+)", data)

    hours = extract(r"Power On Hours:\s+(\d+)", data)
    cycles = extract(r"Power Cycles:\s+(\d+)", data)

    # ------------------------------
    # Rich Table
    # ------------------------------
    console.rule(f"[bold blue]{device}[/bold blue]")

    info_table = Table(show_header=False, show_edge=False)
    info_table.add_row("Model", model)
    info_table.add_row("Capacity", capacity)
    info_table.add_row("Used Space", used)
    console.print(info_table)

    health_table = Table(title="Health", expand=True)
    health_table.add_column("Metric")
    health_table.add_column("Value", justify="right")

    health_table.add_row("Overall", overall)
    health_table.add_row("Temperature", f"{temp} °C")
    health_table.add_row("Wear", color_percent(wear))
    health_table.add_row("Spare", color_percent(spare))
    console.print(health_table)

    usage_table = Table(title="Usage", expand=True)
    usage_table.add_column("Metric")
    usage_table.add_column("Value", justify="right")
    usage_table.add_row("Data Read", read)
    usage_table.add_row("Data Written", written)
    console.print(usage_table)

    reliability_table = Table(title="Reliability", expand=True)
    reliability_table.add_column("Metric")
    reliability_table.add_column("Value", justify="right")
    reliability_table.add_row("Media Errors", errors)
    reliability_table.add_row("Error Logs", log_entries)
    reliability_table.add_row("Unsafe Shutdowns", unsafe)
    console.print(reliability_table)

    lifetime_table = Table(title="Lifetime", expand=True)
    lifetime_table.add_column("Metric")
    lifetime_table.add_column("Value", justify="right")
    lifetime_table.add_row("Power On Hours", f"{hours} h")
    lifetime_table.add_row("Power Cycles", cycles)
    console.print(lifetime_table)

# ------------------------------
# Main
# ------------------------------

def main():
    if len(sys.argv) > 1:
        disks = [sys.argv[1]]
    else:
        disks = get_disks()

    for d in disks:
        analyze(d)

if __name__ == "__main__":
    main()
