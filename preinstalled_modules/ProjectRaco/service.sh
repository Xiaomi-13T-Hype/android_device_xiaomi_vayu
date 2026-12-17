#!/system/bin/sh

# Wait for boot completion
while [ "$(getprop sys.boot_completed)" != "1" ]; do
    sleep 2
done

MODDIR=${0%/*}
CFG="/data/ProjectRaco/raco.txt"

get_cfg() {
    awk -F'[= ]+' -v key="$1" '$1 == key {val=$2} END {gsub(/\r/, "", val); print val}' "$CFG" 2>/dev/null
}

# Execute the Raco core service in the background (if present)
if [ -x "$MODDIR/CoreSys/raco_service" ]; then
    /system/bin/linker64 "$MODDIR/CoreSys/raco_service" "$MODDIR" &
fi

# Explicitly apply Kobo fast-charge module if configured
KOBO_ENABLED=$(get_cfg "INCLUDE_KOBO")
if [ "$KOBO_ENABLED" = "1" ]; then
    if [ -f "$MODDIR/Scripts/KoboKanaeru.sh" ]; then
        sh "$MODDIR/Scripts/KoboKanaeru.sh" &
    elif [ -x "$MODDIR/Compiled/kobo" ]; then
        /system/bin/linker64 "$MODDIR/Compiled/kobo" &
    fi
fi

# Apply Anya thermal bypass (Raco 5.0 Scripts/AnyaMelfissa.sh or legacy Compiled/anya)
ANYA_ENABLED=$(get_cfg "ANYA")
if [ "$ANYA_ENABLED" = "1" ]; then
    if [ -f "$MODDIR/Scripts/AnyaMelfissa.sh" ]; then
        sh "$MODDIR/Scripts/AnyaMelfissa.sh" &
    elif [ -x "$MODDIR/Compiled/anya" ]; then
        /system/bin/linker64 "$MODDIR/Compiled/anya" melfissa &
    fi
fi

# Launch Anya Flowstate thermal bypass daemon (keeps SoC thermal bypassed and all 8 cores online)
if [ -f "$MODDIR/CoreSys/thermal_flowstate.sh" ]; then
    for p in $(pgrep -f "thermal_flowstate.sh" 2>/dev/null); do
        [ "$p" != "$$" ] && kill "$p" 2>/dev/null
    done
    nohup sh "$MODDIR/CoreSys/thermal_flowstate.sh" </dev/null >/dev/null 2>&1 &
fi

# Ensure all 8 cores online permanently and unlock sysfs permissions
echo 0 > /sys/devices/system/cpu/cpu0/core_ctl/enable 2>/dev/null
echo 0 > /sys/devices/system/cpu/cpu4/core_ctl/enable 2>/dev/null
echo 0 > /sys/devices/system/cpu/cpu7/core_ctl/enable 2>/dev/null
echo 4 > /sys/devices/system/cpu/cpu0/core_ctl/min_cpus 2>/dev/null
echo 3 > /sys/devices/system/cpu/cpu4/core_ctl/min_cpus 2>/dev/null
echo 1 > /sys/devices/system/cpu/cpu7/core_ctl/min_cpus 2>/dev/null
for i in 0 1 2 3 4 5 6 7; do
    echo 1 > /sys/devices/system/cpu/cpu$i/online 2>/dev/null
done
chmod 0664 /sys/devices/system/cpu/cpu*/cpufreq/scaling_* 2>/dev/null
chmod 0664 /sys/devices/system/cpu/cpufreq/policy*/scaling_* 2>/dev/null
chmod 0664 /sys/class/kgsl/kgsl-3d0/devfreq/max_freq 2>/dev/null
chmod 0664 /sys/class/kgsl/kgsl-3d0/devfreq/min_freq 2>/dev/null
chmod 0664 /sys/class/kgsl/kgsl-3d0/max_gpuclk 2>/dev/null

# Execute Ayunda Rusdi (Screen Modifiers) if configured
AYUNDA_RUSDI=$(get_cfg "AYUNDA_RUSDI")
if [ "$AYUNDA_RUSDI" = "1" ]; then
    if [ -f "$MODDIR/Scripts/AyundaRusdi.sh" ]; then
        sh "$MODDIR/Scripts/AyundaRusdi.sh" &
    elif [ -f "$MODDIR/CoreSys/AyundaRusdi.sh" ]; then
        sh "$MODDIR/CoreSys/AyundaRusdi.sh" &
    fi
fi

# Forcefully auto-grant and enable the Game Assistant Accessibility Service
GAME_ASSISTANT=$(get_cfg "GAME_ASSISTANT")
if [ "$GAME_ASSISTANT" = "1" ]; then
    su -c "settings put secure accessibility_enabled 1"
    su -c "CURRENT=\$(settings get secure enabled_accessibility_services); if [ \"\$CURRENT\" = \"null\" ] || [ -z \"\$CURRENT\" ]; then settings put secure enabled_accessibility_services com.kanagawa.yamada.project.raco/.GameAssistantService; else echo \"\$CURRENT\" | grep -q \"com.kanagawa.yamada.project.raco/.GameAssistantService\" || settings put secure enabled_accessibility_services \"\$CURRENT:com.kanagawa.yamada.project.raco/.GameAssistantService\"; fi" &
fi

# RSWAP Boot Initialization (skip if system zram0 is already active)
RSWAP_ENABLED=$(get_cfg "RSWAP")
if [ "$RSWAP_ENABLED" = "1" ] && ! grep -q "zram0" /proc/swaps 2>/dev/null; then
    if [ ! -f /data/ProjectRaco/RSWAP ]; then
        RSWAP_SIZE=$(get_cfg "RSWAP_SIZE")
        if [ -z "$RSWAP_SIZE" ]; then RSWAP_SIZE="4"; fi
        fallocate -l ${RSWAP_SIZE}G /data/ProjectRaco/RSWAP
    fi
    if [ -f /data/ProjectRaco/RSWAP ]; then
        chmod 0600 /data/ProjectRaco/RSWAP
        mkswap /data/ProjectRaco/RSWAP
        if [ -x "$MODDIR/Compiled/rswap" ]; then
            /system/bin/linker64 "$MODDIR/Compiled/rswap" on
        else
            swapon /data/ProjectRaco/RSWAP 2>/dev/null
        fi
        echo 60 > /proc/sys/vm/swappiness
        echo $(( $(cat /proc/sys/vm/min_free_kbytes) * 12 / 10 )) > /proc/sys/vm/min_free_kbytes
    fi
fi

# Wait briefly to ensure services are started
sleep 2

# Send Startup Notification
SILENT_NOTIF=$(get_cfg "SILENT_NOTIF")
if [ "$SILENT_NOTIF" = "0" ]; then
    LEGACY_NOTIF=$(get_cfg "LEGACY_NOTIF")
    if [ "$LEGACY_NOTIF" = "1" ]; then
        su -lp 2000 -c "cmd notification post -S bigtext -t 'Project Raco' 'TagRaco' 'Project Raco - オンライン'" &
    else
        su -lp 2000 -c "cmd notification post -S bigtext -t 'Project Raco' -i file:///data/local/tmp/logo.png -I file:///data/local/tmp/logo.png 'TagRaco' 'Project Raco - オンライン'" &
    fi
fi
