#!/bin/bash

# Color codes
RED="\e[31m"
GREEN="\e[32m"
YELLOW="\e[33m"
BLUE="\e[34m"
CYAN="\e[36m"
BOLD="\e[1m"
RESET="\e[0m"
print_logo() {

    if [ -f /etc/os-release ]; then
        . /etc/os-release
        DISTRO=$ID
    else
        DISTRO="unknown"
    fi

    echo -e "${BLUE}${BOLD}"

    case "$DISTRO" in
opensuse*|suse)
    echo -e "\e[32m${BOLD}"
    cat << EOF
           _______
          /       \\
         /  ▄▄▄▄▄   \\
        |  ▄███████▄  |
        |  ███▀▀▀▀███  |
         \\  ▀███▄▄▄██▀  /
          \\      ▀▀▀     /
           \\_____________/

           openSUSE Leap $VERSION_ID
EOF
;;
        ubuntu)
            cat << "EOF"
        _ _ _
     --- (_)__  __ __
     --  / / _ \/ // /
     -  / /  __/ ,< /
        /_/\___/_/|_|
            Ubuntu
EOF
        ;;

        fedora)
            cat << "EOF"
        _______
       / ____  \
      | |    | |  Fedora
      | |____| |
       \________/
EOF
        ;;

        arch)
            cat << "EOF"
           /\
          /  \
         / /\ \
        / ____ \
       /_/    \_\
            Arch Linux
EOF
        ;;

        *)
            cat << "EOF"
        Linux
EOF
        ;;
    esac

    echo -e "${RESET}"
}

systeminfo() {
    echo -e "${BOLD}${BLUE}System Information${RESET}"
    echo -e "${BLUE}-------------------------------------------------${RESET}"

    # User & Host
    echo -e "${CYAN}User:${RESET} $(whoami)@$(hostname -f)"

    # OS
    OS=$(lsb_release -d 2>/dev/null | cut -f2- || echo "N/A")
    echo -e "${CYAN}Operating System:${RESET} $OS"

    # Host Model
    HOST_MODEL=$(cat /sys/class/dmi/id/product_name 2>/dev/null || echo "N/A")
    echo -e "${CYAN}Host Model:${RESET} $HOST_MODEL"

    # Kernel & Uptime
    echo -e "${CYAN}Kernel Version:${RESET} $(uname -r)"
    UPTIME=$(awk '{print int($1/86400)" days, "int(($1%86400)/3600)" hours, "int(($1%3600)/60)" minutes"}' /proc/uptime)
    echo -e "${CYAN}Uptime:${RESET} $UPTIME"

    # Installed Packages
    if command -v rpm &> /dev/null; then
        PKGS=$(rpm -qa | wc -l)
    elif command -v dpkg &> /dev/null; then
        PKGS=$(dpkg -l | wc -l)
    else
        PKGS="N/A"
    fi
    echo -e "${CYAN}Installed Packages:${RESET} $PKGS"

    # Shell
    echo -e "${CYAN}Shell:${RESET} $SHELL"

    # Display Resolution
    RES=$(xrandr 2>/dev/null | grep '*' | uniq | awk '{print $1}' || echo "N/A")
    echo -e "${CYAN}Display Resolution:${RESET} $RES"

    # Desktop Environment
    if [[ "$XDG_CURRENT_DESKTOP" == *"KDE"* ]]; then
    PLASMA_VERSION=$(plasmashell --version 2>/dev/null | awk '{print $2}')
    echo -e "${CYAN}Desktop Environment:${RESET} KDE Plasma ${PLASMA_VERSION:-Unknown}"
else
    echo -e "${CYAN}Desktop Environment:${RESET} ${XDG_CURRENT_DESKTOP:-N/A}"
fi

    # Display Server
    if [ -n "$WAYLAND_DISPLAY" ]; then
        DS="Wayland"
    elif [ -n "$DISPLAY" ]; then
        DS="X11"
    else
        DS="N/A"
    fi
    echo -e "${CYAN}Display Server:${RESET} $DS"

    # CPU
    CPU=$(lscpu | grep 'Model name' | cut -d: -f2 | xargs)
    echo -e "${CYAN}CPU:${RESET} $CPU"

    # GPU
    GPU=$(lspci | grep -E "VGA|3D" | cut -d':' -f3 | sed 's/^[ \t]*//' || echo "N/A")
    echo -e "${CYAN}GPU:${RESET} $GPU"

    # Memory Usage
    MEM=$(free -h | awk '/Mem/ {printf "%s / %s (%.2f%%)\n", $3, $2, $3/$2 * 100}')
    echo -e "${CYAN}Memory Usage:${RESET} $MEM"

    # Swap Usage
    SWAP=$(free | awk '/Swap/ {printf "%d / %d (%.2f%%)\n", $3/1024, $2/1024, $3/$2*100}' || echo "N/A")
    echo -e "${CYAN}Swap Usage:${RESET} $SWAP"

    # Disk Usage
    DISK=$(df -h / | awk 'NR==2 {printf "%s / %s (%.2f%%) - %s\n", $3, $2, $3/$2 * 100, $1}')
    echo -e "${CYAN}Disk Usage:${RESET} $DISK"

    # Local IP
    IP=$(hostname -I | awk '{print $1}' || echo "N/A")
    echo -e "${CYAN}Local IP:${RESET} $IP"

    # Battery Status
    BATTERY=$(upower -i $(upower -e | grep BAT 2>/dev/null) 2>/dev/null | awk '/state|percentage/ {printf "%s ", $2}')
    echo -e "${CYAN}Battery Status:${RESET} ${BATTERY:-N/A}"

    # Locale
    echo -e "${CYAN}Locale:${RESET} $(locale | grep LANG)"

    echo -e "${BLUE}-------------------------------------------------${RESET}"
}

# Run the function
print_logo
systeminfo

