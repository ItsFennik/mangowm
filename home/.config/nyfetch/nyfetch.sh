#!/usr/bin/env bash
# nyfetch — a theme-aware Gentoo fetch on a frosted glass pane.
#
# Layout: compact 7-line Gentoo mark, a single bordered key column, and a
# separate "colors" box. Real user/hostname, real hardware. Colours come from
# the active Island theme (falling back to the original pastel palette).
#
# Usage: nyfetch [--plain] [--pastel] [--compact] [-h] [-v]
#   --plain    no ANSI colour
#   --pastel   use the original pastel palette instead of the Island theme
#   --compact  skip the leading blank line
#
# Requires a Nerd Font (JetBrainsMono Nerd Font Mono here).
# No dependencies besides coreutils, awk, jq (theme only), and optionally ip/lspci/lscpu.
# Pair with ~/.config/foot/glass.ini + mango blur for the full glass look.

VERSION="2.1"

COLOR=1
COMPACT=0
PASTEL=0
for arg in "$@"; do
  case "$arg" in
    --plain|--no-color) COLOR=0 ;;
    --pastel) PASTEL=1 ;;
    --compact) COMPACT=1 ;;
    -h|--help)
      sed -n '2,17p' "$0" | sed 's/^# \{0,1\}//'
      exit 0
      ;;
    -v|--version) printf 'nyfetch %s\n' "$VERSION"; exit 0 ;;
    *) printf 'nyfetch: unknown option: %s\n' "$arg" >&2; exit 2 ;;
  esac
done
[[ -n ${NO_COLOR:-} ]] && COLOR=0

# ── palette ───────────────────────────────────────────────────────────────
hex_rgb() {
  local h=${1#\#}
  printf '%d %d %d' "$((16#${h:0:2}))" "$((16#${h:2:2}))" "$((16#${h:4:2}))"
}
sgr() {
  local r g b
  read -r r g b <<<"$(hex_rgb "$1")"
  printf '%s[38;2;%d;%d;%dm' "$E" "$r" "$g" "$b"
}

THEME=0
if (( COLOR )); then
  E=$'\e'
  R="$E[0m"
  # Original pastel palette, also the fallback when no Island theme is found.
  printf -v BORDER  '%s[38;2;242;205;220m' "$E"   # box edge      #f2cddc
  printf -v ICON    '%s[38;2;247;241;247m' "$E"   # nerdfont icons#f7f1f7
  printf -v LABEL   '%s[38;2;236;223;237m' "$E"   # keys          #ecdfed
  printf -v VALUE   '%s[38;2;243;238;244m' "$E"   # values        #f3eef4
  printf -v MUTED   '%s[38;2;159;183;198m' "$E"   # punctuation   #9fb7c6
  printf -v GOLD    '%s[38;2;235;205;144m' "$E"   # numbers       #ebcd90
  printf -v PINK    '%s[38;2;238;166;195m' "$E"   # percentages   #eea6c3
  printf -v EYE     '%s[38;2;235;205;144m' "$E"   # logo eye      #ebcd90

  if (( ! PASTEL )); then
    state_dir="${XDG_STATE_HOME:-$HOME/.local/state}/island"
    theme_dir="${ISLAND_THEMES:-$HOME/.config/quickshell/island/themes}"
    theme_id=""
    [[ -r $state_dir/theme ]] && theme_id=$(<"$state_dir/theme")
    theme_file="$theme_dir/$theme_id.json"
    if [[ -n $theme_id && -r $theme_file ]] && command -v jq >/dev/null 2>&1; then
      theme_vars=$(jq -r 'to_entries[] | select(.key != "name") | "\(.key)=\(.value|tostring|@sh)"' "$theme_file" 2>/dev/null) || theme_vars=""
      if [[ -n $theme_vars ]]; then
        eval "$theme_vars"
        ok=1
        for key in fg fg_dim fg_faint accent red green yellow blue magenta cyan; do
          [[ ${!key:-} =~ ^#[0-9a-fA-F]{6}$ ]] || { ok=0; break; }
        done
        if (( ok )); then
          THEME=1
          BORDER=$(sgr "$fg_dim")
          ICON=$(sgr "$accent")
          LABEL=$(sgr "$fg_dim")
          VALUE=$(sgr "$fg")
          MUTED=$(sgr "$fg_faint")
          GOLD=$(sgr "$yellow")
          PINK=$(sgr "$magenta")
          EYE=$(sgr "$yellow")
        fi
      fi
    fi
  fi
else
  E=""; R=""; BORDER=""; ICON=""; LABEL=""; VALUE=""; MUTED=""; GOLD=""; PINK=""; EYE=""
fi

# ── info ──────────────────────────────────────────────────────────────────
U_NAME=${USER:-$(id -un)}
H_NAME=$(hostname 2>/dev/null || echo localhost)

arch=$(uname -m)
os_id=""; os_name="Linux"
if [[ -r /etc/os-release ]]; then
  os_id=$(. /etc/os-release; printf '%s' "${ID:-}")
  os_name=$(. /etc/os-release; printf '%s' "${PRETTY_NAME:-${NAME:-Linux}}")
fi
DISTRO="$os_name $arch"

KERNEL="Linux $(uname -r)"

if command -v openrc >/dev/null 2>&1; then
  v=$(openrc --version 2>/dev/null | sed -n 's/.*OpenRC) \([0-9][0-9.]*\).*/\1/p')
  INIT="openrc${v:+ $v}"
elif command -v systemctl >/dev/null 2>&1; then
  INIT="systemd $(systemctl --version 2>/dev/null | awk 'NR==1{print $2}')"
elif command -v dinit >/dev/null 2>&1; then
  INIT="dinit $(dinit --version 2>/dev/null | awk 'NR==1{print $NF}')"
else
  INIT=$(ps -p 1 -o comm= 2>/dev/null || echo init)
fi

shell_bin=$(basename "${SHELL:-sh}")
case "$shell_bin" in
  zsh)  SHELL_V="zsh $(zsh --version 2>/dev/null | awk '{print $2}')" ;;
  bash) SHELL_V="bash ${BASH_VERSION%%(*}" ;;
  fish) SHELL_V="fish $(fish --version 2>/dev/null | awk '{print $3}')" ;;
  *)    SHELL_V="$shell_bin" ;;
esac

CPU_NAME=$(awk -F': ' '/model name/ {print $2; exit}' /proc/cpuinfo)
CPU_NAME=$(sed -E 's/ [0-9]+-Core Processor//; s/ [0-9]+-Core//; s/ CPU//; s/ Processor//; s/\(R\)//g; s/\(TM\)//g; s/ +/ /g' <<<"$CPU_NAME")
CPU_THREADS=$(nproc 2>/dev/null || grep -c '^processor' /proc/cpuinfo)
cpu_mhz=$(lscpu 2>/dev/null | awk -F: '/CPU max MHz/ {gsub(/ /,"",$2); printf "%.0f", $2; exit}')
[[ -z $cpu_mhz ]] && cpu_mhz=$(awk '/cpu MHz/ {if ($4+0 > m) m=$4+0} END {printf "%.0f", m}' /proc/cpuinfo)
CPU_GHZ=$(awk -v m="${cpu_mhz:-0}" 'BEGIN {printf "%.2f GHz", m/1000}')

read -r mem_total_k mem_avail_k < <(awk '/^MemTotal:/{t=$2} /^MemAvailable:/{a=$2} END{print t+0, a+0}' /proc/meminfo)
mem_used_k=$(( mem_total_k - mem_avail_k ))
read -r MEM_USED MEM_TOTAL MEM_PCT < <(awk -v u="$mem_used_k" -v t="$mem_total_k" 'BEGIN {printf "%.2f %.2f %d", u/1048576, t/1048576, (t?u*100/t:0)}')

read -r d_used d_size d_fs < <(df -B1 --output=used,size,fstype / 2>/dev/null | tail -1)
if [[ -z ${d_used:-} ]]; then
  read -r d_used d_size d_fs < <(df -B1 / 2>/dev/null | tail -1 | awk '{print $3, $2, "unknown"}')
fi
[[ -z ${d_fs:-} ]] && d_fs="unknown"
read -r DISK_USED DISK_TOTAL DISK_PCT < <(awk -v u="${d_used:-0}" -v t="${d_size:-1}" 'BEGIN {printf "%.2f %.2f %d", u/1073741824, t/1073741824, (t?u*100/t:0)}')
DISK_FS=$d_fs

GPU_NAME=""; GPU_TAG=""
gpu_line=$(lspci 2>/dev/null | grep -Ei 'vga compatible controller|3d controller|display controller' | head -1)
if [[ -n $gpu_line ]]; then
  vendor=""
  case "$gpu_line" in
    *NVIDIA*) vendor="NVIDIA " ;;
    *AMD*|*ATI*) vendor="AMD " ;;
    *Intel*) vendor="Intel " ;;
  esac
  GPU_NAME=$(sed -n 's/.*\[\([^]]*\)\].*/\1/p' <<<"$gpu_line")
  if [[ -z $GPU_NAME ]]; then
    GPU_NAME=$(sed -E 's/^.*(VGA compatible controller|3D controller|Display controller): //; s/ \(rev .*\)$//; s/^NVIDIA Corporation //; s/^Advanced Micro Devices, Inc\. \[AMD\/ATI\] //; s/^Intel Corporation //' <<<"$gpu_line")
  fi
  GPU_NAME="$vendor$GPU_NAME"
  case "$gpu_line" in *Intel*) GPU_TAG="[Integrated]" ;; *) GPU_TAG="[Discrete]" ;; esac
else
  GPU_NAME="unknown"; GPU_TAG=""
fi

NET_ADDR="offline"; NET_IF=""
route_line=$(ip route get 1.1.1.1 2>/dev/null | head -1)
if [[ -n $route_line ]]; then
  net_ip=$(awk '{for (i=1;i<=NF;i++) if ($i=="src") {print $(i+1); exit}}' <<<"$route_line")
  net_if=$(awk '{for (i=1;i<=NF;i++) if ($i=="dev") {print $(i+1); exit}}' <<<"$route_line")
  if [[ -n $net_ip && -n $net_if ]]; then
    net_prefix=$(ip -o -4 addr show dev "$net_if" 2>/dev/null | awk '{print $4}' | cut -d/ -f2 | head -1)
    NET_ADDR="$net_ip${net_prefix:+/$net_prefix}"
    NET_IF=$net_if
  fi
fi

# ── icons (all present in JetBrainsMono Nerd Font Mono) ──────────────────
case "$os_id" in
  gentoo) DISTRO_ICON=$'\uf30d' ;;
  arch|artix|endeavouros|manjaro) DISTRO_ICON=$'\uf303' ;;
  *) DISTRO_ICON=$'\uf17c' ;;
esac

USER_V="$VALUE$U_NAME$R"
HOST_V="$VALUE$H_NAME$R"
DISTRO_V="$VALUE$DISTRO$R"
KERNEL_V="$VALUE$KERNEL$R"
INIT_V="$VALUE$INIT$R"
SHELL_VAL="$VALUE$SHELL_V$R"
CPU_V="$VALUE$CPU_NAME$R $MUTED($CPU_THREADS)$R $VALUE@$R $GOLD$CPU_GHZ$R"
MEM_V="$GOLD$MEM_USED GiB$R $MUTED/$R $VALUE$MEM_TOTAL GiB$R $PINK($MEM_PCT%)$R"
DISK_V="$GOLD$DISK_USED GiB$R $MUTED/$R $VALUE$DISK_TOTAL GiB$R $PINK($DISK_PCT%)$R $MUTED- $DISK_FS$R"
GPU_V="$VALUE$GPU_NAME$R${GPU_TAG:+ $MUTED$GPU_TAG$R}"
NET_V="$VALUE$NET_ADDR$R${NET_IF:+ $MUTED($NET_IF)$R}"

icons=(
  $'\uf007'   # user
  $'\uf108'   # hname
  "$DISTRO_ICON"
  $'\uf013'   # kernel
  $'\uf0ad'   # initsys
  $'\uf489'   # shell
  $'\uf2db'   # cpu
  $'\uf1c0'   # memory
  $'\uf0a0'   # disk
  $'\uf26c'   # gpu
  $'\uf0ac'   # network
)
labels=(user hname distro kernel initsys shell cpu memory disk gpu network)
values=("$USER_V" "$HOST_V" "$DISTRO_V" "$KERNEL_V" "$INIT_V" "$SHELL_VAL" "$CPU_V" "$MEM_V" "$DISK_V" "$GPU_V" "$NET_V")
row_count=${#labels[@]}
BOX_H=$(( row_count + 2 ))

# ── Gentoo small mark ────────────────────────────────────────────────────
LOGO_W=13
logo=(
'   _-----_'
'  (       \'
'  \    0   \'
'   \        )'
'   /      _/'
'  (     _-'
'  \____-'
)
LOGO_H=${#logo[@]}
LOGO_TOP=$(( (BOX_H - LOGO_H) / 2 ))

box_top="${BORDER}╭───────────╮${R}"
box_bottom="${BORDER}╰───────────╯${R}"

if (( THEME )); then
  # blue → magenta → accent, from the active Island palette
  stops=(
    "$(hex_rgb "$blue")"
    "$(hex_rgb "$magenta")"
    "$(hex_rgb "$accent")"
  )
else
  # cyan → periwinkle → lilac → pink
  stops=(
    "112 210 242"
    "150 178 242"
    "190 150 236"
    "240 140 190"
  )
fi

colorize_logo() { # row text → ANSI string
  local row=$1 text=$2 out="" i ch code r g b
  local n=${#stops[@]} idx frac r1 g1 b1 r2 g2 b2
  if (( row >= LOGO_H - 1 )); then
    idx=$(( n - 2 )); frac=100
  else
    idx=$(( (n - 1) * row / (LOGO_H - 1) ))
    frac=$(( ((n - 1) * row) % (LOGO_H - 1) * 100 / (LOGO_H - 1) ))
  fi
  read -r r1 g1 b1 <<<"${stops[idx]}"
  read -r r2 g2 b2 <<<"${stops[idx + 1]}"
  r=$(( (r1 * (100 - frac) + r2 * frac) / 100 ))
  g=$(( (g1 * (100 - frac) + g2 * frac) / 100 ))
  b=$(( (b1 * (100 - frac) + b2 * frac) / 100 ))

  for (( i = 0; i < ${#text}; i++ )); do
    ch=${text:i:1}
    if [[ $ch == "0" ]]; then
      code=$EYE   # the eye
    else
      printf -v code '%s[38;2;%d;%d;%dm' "$E" "$r" "$g" "$b"
    fi
    out+="$code$ch"
  done
  printf '%s%s' "$out" "$R"
}

key_line() { # icon label → boxed key cell
  local icon=$1 label=$2 lab
  printf -v lab '%-7s' "$label"
  printf '%s│%s %s%s%s %s%s%s %s│%s' \
    "$BORDER" "$R" "$ICON" "$icon" "$R" "$LABEL" "$lab" "$R" "$BORDER" "$R"
}

# ── layout ───────────────────────────────────────────────────────────────
(( COMPACT )) || printf '\n'
INDENT="   "
GAP="   "

for (( r = 0; r < BOX_H; r++ )); do
  plain=""
  if (( r >= LOGO_TOP && r < LOGO_TOP + LOGO_H )); then
    plain=${logo[r - LOGO_TOP]}
  fi
  pad=$(( LOGO_W - ${#plain} ))
  (( pad < 0 )) && pad=0
  art=""
  if [[ -n $plain ]]; then
    (( COLOR )) && art=$(colorize_logo $(( r - LOGO_TOP )) "$plain") || art=$plain
  fi

  if (( r == 0 )); then
    printf '%s%s%*s%s%s\n' "$INDENT" "$art" "$pad" "" "$GAP" "$box_top"
  elif (( r <= row_count )); then
    idx=$(( r - 1 ))
    printf '%s%s%*s%s%s  %s\n' "$INDENT" "$art" "$pad" "" "$GAP" \
      "$(key_line "${icons[idx]}" "${labels[idx]}")" "${values[idx]}"
  else
    printf '%s%s%*s%s%s\n' "$INDENT" "$art" "$pad" "" "$GAP" "$box_bottom"
  fi
done

# ── colours box ──────────────────────────────────────────────────────────
printf '\n'
printf '%s%*s%s%s\n' "$INDENT" "$LOGO_W" "" "$GAP" "$box_top"
dots=""
if (( THEME )); then
  dot_colors=(
    "$(hex_rgb "$red")" "$(hex_rgb "$green")" "$(hex_rgb "$yellow")"
    "$(hex_rgb "$blue")" "$(hex_rgb "$magenta")" "$(hex_rgb "$cyan")" "$(hex_rgb "$fg")"
  )
else
  dot_colors=( "191 191 191" "246 243 246" "242 166 194" "111 198 234" "183 167 232" "240 164 160" "134 183 242" )
fi
for c in "${dot_colors[@]}"; do
  read -r dr dg db <<<"$c"
  if (( COLOR )); then
    printf -v dcode '%s[38;2;%d;%d;%dm' "$E" "$dr" "$dg" "$db"
    dots+="$dcode●$R "
  else
    dots+="● "
  fi
done
dots=${dots% }
printf '%s%*s%s%s  %s\n' "$INDENT" "$LOGO_W" "" "$GAP" "$(key_line $'\uf1fc' colors)" "$dots"
printf '%s%*s%s%s\n' "$INDENT" "$LOGO_W" "" "$GAP" "$box_bottom"
