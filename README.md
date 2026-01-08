# Server Performance Stats

A bash script that displays comprehensive server performance statistics with color-coded output.

## Project URL
This project is part of [Roadmap.sh](https://roadmap.sh/projects/server-stats) projects.

## Quick Start

```bash
./server-stats.sh
```

## What It Shows

| Metric | Details |
|--------|---------|
| **CPU** | Total CPU usage % |
| **Memory** | Total, Used, Free (GB and %) |
| **Disk** | Total, Used, Free (GB and %) |
| **Top 5 CPU Processes** | By CPU usage % |
| **Top 5 Memory Processes** | By memory usage % |
| **Bonus Stats** | OS version, uptime, load average, logged-in users, failed logins |

## Key Commands Used

```bash
top -bn1                    # CPU usage
free -b                     # Memory info
df -B1 /                    # Disk space
ps aux --sort=-%cpu        # Top processes
cat /proc/uptime           # System uptime
cat /proc/loadavg          # Load average
who                         # Logged-in users
```

## Bash Concepts

- **Variables**: Store values with `VAR="value"`
- **Command Substitution**: Capture output with `$( command )`
- **Piping**: Chain commands with `|`
- **Arithmetic**: Use `$(( ))` for math or `awk` for decimals
- **Functions**: Reusable code blocks with parameters
- **Color Codes**: ANSI escape sequences like `\033[0;31m`
- **Text Processing**: `awk`, `grep`, `sort` to extract and format data

## Enhancement Ideas

- Add logging to file with timestamps
- Include network interface stats
- Monitor service status
- Check CPU temperature
- Schedule with cron job
- Output as JSON
- Add alert thresholds
