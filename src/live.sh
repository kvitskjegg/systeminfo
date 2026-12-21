#!/bin/bash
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


UPTIME=$(awk '{
    printf "%d d, %d h, %d min",
        int($1/86400),
        int(($1%86400)/3600),
        int(($1%3600)/60)
}' /proc/uptime)

emit() { printf '%s\t%s\n' "$1" "${2:-N/A}"; }
emit temperature "$CPU_TEMP"
emit memory "$MEM_H"
emit memory_percent "$MEM_PERCENT"
emit swap "$SWAP"
emit disk "$DISK_H"
emit disk_percent "$DISK_PERCENT"
emit battery "$BAT"
emit uptime "$UPTIME"

emit disk_available "$(df -h --output=avail / 2>/dev/null | tail -1 | xargs)"
