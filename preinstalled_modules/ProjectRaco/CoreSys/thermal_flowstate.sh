#!/system/bin/sh
# Project Raco - Anya Flowstate Thermal Bypass Daemon (-274°C)
# Supports both Raco 5.0 (ANYA=1) and legacy (ANYA 1) config formats.
# Disables SoC/CPU/GPU thermal zones (preserving battery/USB/charger safety),
# stops userspace thermal daemons, resets CPU/GPU cooling states, and keeps all 8 cores online.

get_anya_state() {
    awk -F'[= ]+' '/^ANYA[= ]/ {val=$2} END {gsub(/\r/, "", val); print val}' /data/ProjectRaco/raco.txt 2>/dev/null
}

while true; do
    ANYA_STATE=$(get_anya_state)
    if [ "$ANYA_STATE" = "1" ]; then
        # 1. Stop userspace thermal management services (keep vendor.thermal-hal alive for sensors)
        for svc in mi_thermald vendor.thermal-engine thermal-engine thermald; do
            if [ "$(getprop init.svc.$svc 2>/dev/null)" = "running" ]; then
                stop "$svc" 2>/dev/null
                setprop ctl.stop "$svc" 2>/dev/null
            fi
        done

        # 2. Force SoC/CPU/GPU thermal zones into disabled mode (-274°C), preserving battery/USB/charger zones
        for tz in /sys/class/thermal/thermal_zone*; do
            [ -f "$tz/mode" ] || continue
            tz_type=$(cat "$tz/type" 2>/dev/null)
            case "$tz_type" in
                *batt*|*usb*|*bms*|*chg*|*charger*|*vbat*|*ibat*|*bcl*|*pm8150b*)
                    continue
                    ;;
            esac
            cur_mode=$(cat "$tz/mode" 2>/dev/null)
            if [ "$cur_mode" != "disabled" ]; then
                chmod 0664 "$tz/mode" 2>/dev/null
                echo disabled > "$tz/mode" 2>/dev/null
            fi
        done

        # 3. Reset CPU/GPU thermal cooling devices to 0 so frequencies are not throttled
        for cd in /sys/class/thermal/cooling_device*; do
            cd_type=$(cat "$cd/type" 2>/dev/null)
            case "$cd_type" in
                thermal-cpufreq-*|thermal-devfreq-*)
                    cur_st=$(cat "$cd/cur_state" 2>/dev/null)
                    if [ "$cur_st" != "0" ] && [ -n "$cur_st" ]; then
                        chmod 0664 "$cd/cur_state" 2>/dev/null
                        echo 0 > "$cd/cur_state" 2>/dev/null
                    fi
                    ;;
            esac
        done

        # 4. Keep core_ctl disabled and all 8 CPU cores online at full max frequency
        for c in 0 4 7; do
            if [ -d "/sys/devices/system/cpu/cpu$c/core_ctl" ]; then
                [ "$(cat /sys/devices/system/cpu/cpu$c/core_ctl/enable 2>/dev/null)" != "0" ] && \
                    echo 0 > "/sys/devices/system/cpu/cpu$c/core_ctl/enable" 2>/dev/null
            fi
        done

        for i in 0 1 2 3 4 5 6 7; do
            if [ -f "/sys/devices/system/cpu/cpu$i/online" ]; then
                [ "$(cat /sys/devices/system/cpu/cpu$i/online 2>/dev/null)" != "1" ] && \
                    echo 1 > "/sys/devices/system/cpu/cpu$i/online" 2>/dev/null
            fi
        done

        for pol in /sys/devices/system/cpu/cpufreq/policy*; do
            cmax=$(cat "$pol/cpuinfo_max_freq" 2>/dev/null)
            smax=$(cat "$pol/scaling_max_freq" 2>/dev/null)
            if [ -n "$cmax" ] && [ -n "$smax" ] && [ "$smax" -lt "$cmax" ]; then
                chmod 0664 "$pol/scaling_max_freq" 2>/dev/null
                echo "$cmax" > "$pol/scaling_max_freq" 2>/dev/null
            fi
        done

        # 5. Keep Xiaomi thermal_message in nolimits mode (20) and KGSL GPU unthrottled
        if [ -f /sys/class/thermal/thermal_message/sconfig ]; then
            if [ "$(cat /sys/class/thermal/thermal_message/sconfig 2>/dev/null)" != "20" ]; then
                chmod 0664 /sys/class/thermal/thermal_message/sconfig 2>/dev/null
                echo 20 > /sys/class/thermal/thermal_message/sconfig 2>/dev/null
            fi
        fi
        if [ -d /sys/class/kgsl/kgsl-3d0 ]; then
            for knode in throttling bus_split thermal_pwrlevel max_pwrlevel; do
                if [ -f "/sys/class/kgsl/kgsl-3d0/$knode" ] && [ "$(cat "/sys/class/kgsl/kgsl-3d0/$knode" 2>/dev/null)" != "0" ]; then
                    chmod 0664 "/sys/class/kgsl/kgsl-3d0/$knode" 2>/dev/null
                    echo 0 > "/sys/class/kgsl/kgsl-3d0/$knode" 2>/dev/null
                fi
            done
        fi
    fi
    sleep 3
done
