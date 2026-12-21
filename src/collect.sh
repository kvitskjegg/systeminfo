#!/bin/bash

# -------------------------------------------------
# System
# -------------------------------------------------

OS=$(grep PRETTY_NAME /etc/os-release | cut -d '"' -f2)

HOST_MODEL=$(cat /sys/class/dmi/id/product_name 2>/dev/null)

KERNEL=$(uname -r)

UPTIME=$(awk '{
    printf "%d d, %d h, %d min",
        int($1/86400),
        int(($1%86400)/3600),
        int(($1%3600)/60)
}' /proc/uptime)

PKGS="N/A"
family=$( . /etc/os-release 2>/dev/null; printf ' %s %s ' "$ID" "$ID_LIKE" )
case "$family" in
    *" arch "*|*" cachyos "*|*" manjaro "*) manager=pacman ;;
    *" debian "*|*" ubuntu "*) manager=dpkg ;;
    *" suse "*|*" opensuse"*|*" fedora "*|*" rhel "*) manager=rpm ;;
    *)
        if [[ -d /var/lib/pacman/local ]]; then manager=pacman
        elif [[ -f /var/lib/dpkg/status ]]; then manager=dpkg
        else manager=rpm
        fi ;;
esac
case "$manager" in
    pacman) PKGS=$(set -o pipefail; pacman -Qq | wc -l) || PKGS="N/A" ;;
    dpkg) PKGS=$(set -o pipefail; dpkg-query -W -f='${db:Status-Status}\n' | awk '$1=="installed"{n++} END{print n+0}') || PKGS="N/A" ;;
    rpm) PKGS=$(set -o pipefail; rpm -qa | wc -l) || PKGS="N/A" ;;
esac

# -------------------------------------------------
# Skjerm og skrivebord
# -------------------------------------------------
if command -v kscreen-doctor &>/dev/null; then
    RES=$(
        kscreen-doctor -o 2>/dev/null |
        awk '/Geometry:/ {
            if (match($0, /[0-9]+x[0-9]+/)) {
                print substr($0, RSTART, RLENGTH)
                exit
            }
        }'
    )
elif command -v xrandr &>/dev/null; then
    RES=$(xrandr 2>/dev/null | awk '/\*/ {print $1; exit}')
else
    RES="N/A"
fi

RES="${RES:-N/A}"

if [[ "$XDG_CURRENT_DESKTOP" == *KDE* ]]; then
    PLASMA_VERSION=$(plasmashell --version 2>/dev/null | awk '{print $2}')
    DESKTOP="KDE Plasma ${PLASMA_VERSION:-Unknown}"
else
    DESKTOP="${XDG_CURRENT_DESKTOP:-N/A}"
fi

if [ -n "$WAYLAND_DISPLAY" ]; then
    DS="Wayland"
elif [ -n "$DISPLAY" ]; then
    DS="X11"
else
    DS="N/A"
fi


# -------------------------------------------------
# CPU
# -------------------------------------------------

CPU=$(grep "model name" /proc/cpuinfo |
    head -1 |
    cut -d: -f2 |
    xargs)

if command -v sensors &>/dev/null; then
    CPU_TEMP=$(
        sensors 2>/dev/null |
        awk '
            /Package id 0:/ || /Tctl:/ {
                for (i = 1; i <= NF; i++) {
                    if ($i ~ /^[+-][0-9.]+°C$/) {
                        print $i
                        exit
                    }
                }
            }
        '
    )
else
    CPU_TEMP="sensors is not installed"
fi


# -------------------------------------------------
# GPU
# -------------------------------------------------

# -------------------------------------------------
# GPU
# -------------------------------------------------

# Hent GPU-namn
mapfile -t GPUS < <(
    lspci 2>/dev/null |
    awk '/VGA compatible controller|3D controller|Display controller/ {
        sub(/^[^ ]+ /, "")
        sub(/^[^:]+: /, "")
        print
    }'
)

GPU1="${GPUS[0]:-N/A}"
GPU2="${GPUS[1]:-N/A}"


# Keep one driver entry per PCI graphics device.
mapfile -t GPU_DRIVERS < <(
    lspci -k 2>/dev/null | awk '
        /^[^[:space:]]/ {
            if (gpu) print driver;
            gpu = /VGA compatible controller|3D controller|Display controller/;
            driver = "N/A";
        }
        gpu && /Kernel driver in use:/ {
            sub(/^[[:space:]]*Kernel driver in use:[[:space:]]*/, ""); driver = $0;
        }
        END { if (gpu) print driver; }
    '
)
GPU1_DRIVER="${GPU_DRIVERS[0]:-N/A}"
GPU2_DRIVER="${GPU_DRIVERS[1]:-N/A}"

# -------------------------------------------------
# OpenGL
# -------------------------------------------------

if command -v glxinfo &>/dev/null; then
    GLX=$(glxinfo 2>/dev/null)

    OPENGL_RENDERER=$(
        printf "%s\n" "$GLX" |
        grep "OpenGL renderer string" |
        cut -d: -f2- |
        xargs
    )

    OPENGL_VERSION=$(
        printf "%s\n" "$GLX" |
        grep "OpenGL version string" |
        cut -d: -f2- |
        xargs
    )

    OPENGL_CORE=$(
        printf "%s\n" "$GLX" |
        grep "OpenGL core profile version string" |
        cut -d: -f2- |
        xargs
    )

    OPENGL_ES=$(
        printf "%s\n" "$GLX" |
        grep "OpenGL ES profile version string" |
        cut -d: -f2- |
        xargs
    )

else

    OPENGL_RENDERER="glxinfo is not installed"
    OPENGL_VERSION="N/A"
    OPENGL_CORE="N/A"
    OPENGL_ES="N/A"

fi


# -------------------------------------------------
# Vulkan
# -------------------------------------------------

if command -v vulkaninfo &>/dev/null; then

    VK=$(
        vulkaninfo --summary 2>/dev/null |
        grep "Vulkan Instance Version" |
        awk '{print $4}'
    )

else
    VK="N/A"
fi


# -------------------------------------------------
# Minne
# -------------------------------------------------

MEM_TOTAL=$(free | awk '/Mem:/ {print $2}')
MEM_USED=$(free | awk '/Mem:/ {print $3}')

MEM_PERCENT=$((MEM_USED * 100 / (MEM_TOTAL > 0 ? MEM_TOTAL : 1)))

MEM_H=$(free -h |
    awk '/Mem:/ {print $3 " / " $2}')

SWAP=$(free -h |
    awk '/Swap:/ {print $3 " / " $2}')


# -------------------------------------------------
# Disk
# -------------------------------------------------

DISK_PERCENT=$(
    df / |
    awk 'NR==2 {
        gsub("%","")
        print $5
    }'
)

DISK_H=$(
    df -h / |
    awk 'NR==2 {
        print $3 " / " $2
    }'
)


# -------------------------------------------------
# Nettverk
# -------------------------------------------------

IFACE=$(ip -4 route show default 2>/dev/null | awk '{for(i=1;i<NF;i++) if($i=="dev"){print $(i+1); exit}}')
IP=""
if [[ -n "$IFACE" ]]; then
    IP=$(ip -o -4 addr show dev "$IFACE" scope global 2>/dev/null | awk '{split($4,a,"/"); print a[1]; exit}')
fi
if [[ -z "$IP" ]]; then
    IP=$(hostname -I 2>/dev/null | awk '{print $1}')
fi


# -------------------------------------------------
# Batteri
# -------------------------------------------------

BAT="N/A"

if command -v upower &>/dev/null; then

    BAT_DEVICE=$(
        upower -e |
        grep BAT |
        head -1
    )

    if [ -n "$BAT_DEVICE" ]; then

        BAT=$(
            upower -i "$BAT_DEVICE" 2>/dev/null |
            awk '/percentage/ {
                print $2
            }'
        )

    fi
fi


# -------------------------------------------------
# Machine-readable output for Rust
emit() { printf '%s\t%s\n' "$1" "${2:-N/A}"; }
emit os "$OS"
emit machine "$HOST_MODEL"
emit user "$(whoami)@$(hostname)"
emit kernel "$KERNEL"
emit uptime "$UPTIME"
emit packages "$PKGS"
emit shell "$SHELL"
emit resolution "$RES"
emit desktop "$DESKTOP"
emit session "$DS"
emit cpu "$CPU"
emit temperature "$CPU_TEMP"
emit gpu1 "$GPU1"
emit gpu1_driver "$GPU1_DRIVER"
emit gpu2 "$GPU2"
emit gpu2_driver "$GPU2_DRIVER"
emit renderer "$OPENGL_RENDERER"
emit opengl "$OPENGL_VERSION"
emit core "$OPENGL_CORE"
emit es "$OPENGL_ES"
emit vulkan "$VK"
emit memory "$MEM_H"
emit memory_percent "$MEM_PERCENT"
emit swap "$SWAP"
emit disk "$DISK_H"
emit disk_percent "$DISK_PERCENT"
emit ip "$IP"
emit battery "$BAT"

emit disk_available "$(df -h --output=avail / 2>/dev/null | tail -1 | xargs)"
emit filesystem "$(findmnt -n -o FSTYPE --target / 2>/dev/null)"
emit interface "$IFACE"
