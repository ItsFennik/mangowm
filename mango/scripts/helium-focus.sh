#!/bin/sh
# Super+B: focus a visible Helium window; else bring the hidden warm one to the
# current tag; else launch Helium.
j=$(mmsg get all-clients)
vis=$(echo "$j" | jq -r '[.clients[] | select((.appid|test("helium";"i")) and .is_visible)][0].id // empty')
if [ -n "$vis" ]; then mmsg dispatch focusid client,"$vis"; exit; fi
hid=$(echo "$j" | jq -r '[.clients[] | select(.appid|test("helium";"i"))][0].id // empty')
if [ -n "$hid" ]; then
    cur=$(mmsg get all-tags | jq -r '[.all_tags[0].tags[] | select(.is_active)][0].index')
    mmsg dispatch tag,"${cur:-1}",0 client,"$hid"
    mmsg dispatch focusid client,"$hid"
else
    setsid -f /home/larry/.local/bin/helium >/dev/null 2>&1
fi
