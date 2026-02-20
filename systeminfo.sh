#!/bin/bash

systeminfo() {
    echo "System Information"
    echo "-------------------------------------------------"
    echo "User: $(whoami)@$(hostname)"
    echo "Operating System: $(lsb_release -d | cut -f2-)"
    echo "Host Model: $(cat /sys/class/dmi/id/product_name 2>/dev/null || echo "N/A")"
    echo "Kernel Version: $(uname -r)"
    echo "Uptime: $(uptime | awk -F'up ' '{print $2}')"
    echo "Installed Packages: $(rpm -qa | wc -l)"
    echo "Shell: $SHELL"
    echo "Display Resolution: $(xrandr | grep '*' | uniq | awk '{print $1}' || echo "N/A")"
    echo "Desktop Environment: ${XDG_CURRENT_DESKTOP:-"N/A"}"
    echo "Window Manager: KWin (Wayland)"
    echo "Display Server: ${WAYLAND_DISPLAY:+Wayland} ${DISPLAY:+X11}"
    echo "CPU: $(lscpu | grep 'Model name' | cut -d: -f2 | xargs)"
    echo "GPU: $(lspci | grep -i 'vga' | awk '{for(i=1;i<=NF;i++){if($i ~ /[0-9]/) {j=i}}; for(i=1;i<=j;i++) printf $i " "; print "";}')"
    echo "Memory Usage: $(free -h | awk '/Mem/ {printf "%s / %s (%.2f%%)\n", $3, $2, $3/$2 * 100}')"
    echo "Swap Usage: $(free -h | awk '/Swap/ {printf "%s / %s (%.2f%%)\n", $3, $2, $3/$2 * 100}')"
    echo "Disk Usage: $(df -h / | awk 'NR==2 {printf "%s / %s (%.2f%%) - %s\n", $3, $2, $3/$2 * 100, $1}')"
    echo "Local IP: $(hostname -I | awk '{print $1}')"
    echo "Battery Status: $(upower -i $(upower -e | grep BAT) | grep -E 'percentage|state' || echo "N/A")"
    echo "Locale: $(locale | grep LANG)"
    echo "-------------------------------------------------"
}

# Run the function
systeminfo
