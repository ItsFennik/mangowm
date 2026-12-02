#!/bin/sh
# Keep one Helium loaded but hidden on Mango's special tag 0 (like Hyprland's
# special:browser warm LibreWolf). Super+B (helium-focus.sh) pulls it out.
# Respawns ~1 s after the last Helium window closes.
HELIUM="/home/larry/.local/bin/helium"
ids() { mmsg get all-clients 2>/dev/null | jq -r '.clients[] | select(.appid|test("helium";"i")) | .id'; }

while :; do
    if [ -z "$(ids)" ]; then
        setsid -f $HELIUM >/dev/null 2>&1
        i=0
        while [ $i -lt 100 ] && [ -z "$(ids)" ]; do sleep 0.1; i=$((i+1)); done
        id=$(ids | head -n1)
        [ -n "$id" ] && mmsg dispatch tag_special_silent client,"$id" >/dev/null
    fi
    sleep 1
done
