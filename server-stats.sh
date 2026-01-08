#!/bin/bash

##############################################################################
# Server Performance Stats Script
# This script displays comprehensive server performance statistics
##############################################################################

# Color codes for better readability
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to print section headers
print_header() {
    echo -e "\n${BLUE}========== $1 ==========${NC}\n"
}

# Function to print formatted lines
print_line() {
    printf "%-40s: %s\n" "$1" "$2"
}

##############################################################################
# 1. CPU USAGE
##############################################################################
print_header "CPU USAGE"

# Get total CPU usage across all cores
# 'grep "cpu " /proc/stat' shows CPU statistics
# We calculate the usage by comparing two snapshots of CPU time
cpu_usage=$(top -bn1 | grep "Cpu(s)" | sed "s/.*, *\([0-9.]*\)%* id.*/\1/" | awk '{print 100 - $1}')
print_line "Total CPU Usage" "${GREEN}${cpu_usage}%${NC}"

##############################################################################
# 2. MEMORY USAGE
##############################################################################
print_header "MEMORY USAGE"

# Get memory information from /proc/meminfo
# MemTotal: Total usable RAM
# MemAvailable: Available memory for starting new applications
total_mem=$(free -b | grep Mem | awk '{print $2}')
used_mem=$(free -b | grep Mem | awk '{print $3}')
free_mem=$(free -b | grep Mem | awk '{print $4}')

# Convert to human-readable format (GB)
total_mem_gb=$(awk "BEGIN {printf \"%.2f\", $total_mem / 1024 / 1024 / 1024}")
used_mem_gb=$(awk "BEGIN {printf \"%.2f\", $used_mem / 1024 / 1024 / 1024}")
free_mem_gb=$(awk "BEGIN {printf \"%.2f\", $free_mem / 1024 / 1024 / 1024}")

# Calculate percentage
mem_percent=$(awk "BEGIN {printf \"%.2f\", ($used_mem * 100) / $total_mem}")

print_line "Total Memory" "${BLUE}${total_mem_gb} GB${NC}"
print_line "Used Memory" "${RED}${used_mem_gb} GB${NC}"
print_line "Free Memory" "${GREEN}${free_mem_gb} GB${NC}"
print_line "Memory Usage Percentage" "${YELLOW}${mem_percent}%${NC}"

##############################################################################
# 3. DISK USAGE
##############################################################################
print_header "DISK USAGE (Root Partition)"

# Get disk usage for root partition
# df -B1 returns values in bytes
total_disk=$(df -B1 / | tail -1 | awk '{print $2}')
used_disk=$(df -B1 / | tail -1 | awk '{print $3}')
free_disk=$(df -B1 / | tail -1 | awk '{print $4}')

# Convert to human-readable format (GB)
total_disk_gb=$(awk "BEGIN {printf \"%.2f\", $total_disk / 1024 / 1024 / 1024}")
used_disk_gb=$(awk "BEGIN {printf \"%.2f\", $used_disk / 1024 / 1024 / 1024}")
free_disk_gb=$(awk "BEGIN {printf \"%.2f\", $free_disk / 1024 / 1024 / 1024}")

# Calculate percentage
disk_percent=$(awk "BEGIN {printf \"%.2f\", ($used_disk * 100) / $total_disk}")

print_line "Total Disk Space" "${BLUE}${total_disk_gb} GB${NC}"
print_line "Used Disk Space" "${RED}${used_disk_gb} GB${NC}"
print_line "Free Disk Space" "${GREEN}${free_disk_gb} GB${NC}"
print_line "Disk Usage Percentage" "${YELLOW}${disk_percent}%${NC}"

##############################################################################
# 4. TOP 5 PROCESSES BY CPU USAGE
##############################################################################
print_header "TOP 5 PROCESSES BY CPU USAGE"

# ps aux: Shows all running processes
# sort -rnk 3: Sort by column 3 (CPU%) in reverse numeric order
# head -6: Get 6 lines (header + 5 processes)
ps aux --sort=-%cpu | head -6 | tail -5 | awk '{printf "%-8s %-40s %6s%%\n", $1, $11, $3}'

##############################################################################
# 5. TOP 5 PROCESSES BY MEMORY USAGE
##############################################################################
print_header "TOP 5 PROCESSES BY MEMORY USAGE"

# ps aux --sort=-%mem: Sort by column 4 (MEM%) in reverse numeric order
ps aux --sort=-%mem | head -6 | tail -5 | awk '{printf "%-8s %-40s %6s%%\n", $1, $11, $4}'

##############################################################################
# STRETCH GOALS: Additional Statistics
##############################################################################

print_header "SYSTEM INFORMATION"

# Operating System Version
os_version=$(cat /etc/os-release | grep PRETTY_NAME | cut -d'"' -f2)
print_line "OS Version" "${GREEN}${os_version}${NC}"

# System Uptime
# The first value in /proc/uptime is uptime in seconds
uptime_seconds=$(cat /proc/uptime | awk '{print int($1)}')
uptime_days=$((uptime_seconds / 86400))
uptime_hours=$(((uptime_seconds % 86400) / 3600))
uptime_minutes=$(((uptime_seconds % 3600) / 60))
print_line "System Uptime" "${BLUE}${uptime_days}d ${uptime_hours}h ${uptime_minutes}m${NC}"

# Load Average
# /proc/loadavg shows load average for 1, 5, and 15 minutes
load_avg=$(cat /proc/loadavg | awk '{print $1, $2, $3}')
print_line "Load Average (1, 5, 15 min)" "${YELLOW}${load_avg}${NC}"

# Number of CPU Cores
cpu_cores=$(nproc)
print_line "CPU Cores" "${BLUE}${cpu_cores}${NC}"

print_header "USER AND SECURITY"

# Logged in Users
logged_in_users=$(who | wc -l)
print_line "Logged In Users" "${GREEN}${logged_in_users}${NC}"

# Display who is logged in
echo -e "${BLUE}Users:${NC}"
who | awk '{printf "  %-15s from %-20s at %s %s\n", $1, $3, $4, $5}'

# Failed Login Attempts (from auth log - requires root or proper permissions)
echo -e "\n${BLUE}Failed Login Attempts (last 10):${NC}"
if [ -r /var/log/auth.log ]; then
    failed_logins=$(grep "Failed password" /var/log/auth.log | tail -10 | wc -l)
    print_line "Count" "${RED}${failed_logins}${NC}"
    grep "Failed password" /var/log/auth.log | tail -5 | awk '{print "  " $0}'
else
    echo "  (Requires root access to view /var/log/auth.log)"
fi

# Last Boot Time
last_boot=$(last -1 reboot | head -1)
print_line "Last Boot" "${BLUE}${last_boot}${NC}"

print_header "END OF REPORT"
