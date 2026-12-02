#!/bin/sh
# One-shot: once Brave Origin has exited, strip its toolbar down (GTK theme, narrow address bar,
# no bookmarks bar / side panel / Wallet / Leo / VPN / Rewards / home buttons, no tab close X — middle-click closes tabs). Vertical tabs stay on.
P="$HOME/.config/BraveSoftware/Brave-Origin/Default/Preferences"
while pgrep -f '^/opt/brave.com/brave-origin/brave( |$)' >/dev/null; do sleep 1; done
cp -p "$P" "$P.bak-$(date +%F-%H%M)-minimal"
jq '
  .extensions.theme.system_theme = 1
  | .browser.show_home_button = false
  | .bookmark_bar.show_on_all_tabs = false
  | .brave.location_bar_is_wide = false
  | .brave.show_side_panel_button = false
  | .brave.show_bookmarks_button = false
  | .brave.wallet.show_wallet_icon_on_toolbar = false
  | .brave.rewards.show_brave_rewards_button_in_location_bar = false
  | .brave.brave_vpn.show_button = false
  | .brave.ai_chat.show_toolbar_button = false
  | .brave.tabs.vertical_tabs_enabled = true
  | .brave.tabs.always_hide_tab_close_button = true
  | .brave.tabs.middle_click_close_tab_enabled = true
' "$P" > "$P.tmp" && mv "$P.tmp" "$P" && notify-send -a island "Brave Origin" "Minimal toolbar applied — open it again"
