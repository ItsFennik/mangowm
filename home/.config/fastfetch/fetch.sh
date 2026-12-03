#!/usr/bin/env bash
# fennik's fetch: banner + ornaments around fastfetch (config.jsonc), ESV verse of the day at the bottom
# (island/scripts/votd.sh; random ESV fallback offline). FETCH_VERSE=N shows fallback verse N.
# Colours follow the Island theme.

W=63          # width of the fastfetch block (logo 26 + gap 3 + box 34)
IND="  "      # matches logo padding.left
e=$'\e'
# Colours follow the current Island theme (~/.local/state/island/theme → island/themes/<id>.json);
# Tokyo Night if there's none. fastfetch gets a recoloured copy of config.jsonc (cached per theme).
ISLAND="$HOME/.config/quickshell/island"
theme=$(cat "${XDG_STATE_HOME:-$HOME/.local/state}/island/theme" 2>/dev/null)
pal="$ISLAND/themes/$theme.json"
c_accent="#7aa2f7" c_cyan="#7dcfff" c_green="#9ece6a" c_fg="#c0caf5" c_faint="#565f89" c_overlay="#414868"
if [[ -n $theme && -r $pal ]] && command -v jq >/dev/null; then
  eval "$(jq -r '"c_accent=\(.accent|@sh) c_cyan=\(.cyan|@sh) c_green=\(.green|@sh) c_fg=\(.fg|@sh) c_faint=\(.fg_faint|@sh) c_overlay=\(.overlay|@sh)"' "$pal")"
fi
tc() { local x=${1#\#}; printf '%d;%d;%d' "0x${x:0:2}" "0x${x:2:2}" "0x${x:4:2}"; }
mix() { # mix <#a> <#b> <0..100 % of b>
  local a=${1#\#} b=${2#\#} t=$3 i out=""
  for i in 0 2 4; do out+=$(printf '%02x' $(( (0x${a:i:2} * (100 - t) + 0x${b:i:2} * t) / 100 ))); done
  printf '#%s' "$out"
}
c_border=$(mix "$c_overlay" "$c_faint" 50)
R="$e[0m"; P="$e[38;2;$(tc "$c_cyan")m"; L="$e[38;2;$(tc "$c_accent")m"; G="$e[38;2;$(tc "$c_green")m"
B="$e[38;2;$(tc "$c_border")m"; D="$e[38;2;$(tc "$c_faint")m"; Wt="$e[38;2;$(tc "$c_fg")m"; I="$e[3m"

center() { # center <visible-width> <text>
  local pad=$(( (W - $1) / 2 )); printf '%s%*s%s\n' "$IND" "$pad" "" "$2"
}
rep() { local s=""; for ((i = 0; i < $2; i++)); do s+="$1"; done; printf '%s' "$s"; }

banner=(
'    ____                         _   __'
'   / __/ ___    ____    ____    (_) / /__'
'  / /_  / _ \  / __ \  / __ \  / / / //_/'
' / __/ /  __/ / / / / / / / / / / / ,<'
'/_/    \___/ /_/ /_/ /_/ /_/ /_/ /_/|_|'
)
grad=(); for t in 0 25 50 75 100; do grad+=("$e[38;2;$(tc "$(mix "$c_accent" "$c_cyan" $t)")m"); done

sparkles() {
  local s="${D}── ${L}▪ ${D}──────── ${P}◆ ${D}──────── ${L}▪ ${D}──${R}"
  center 29 "$s"
}
rule() { # rule ╭ ╮  |  rule ╰ ╯
  local side=$(( (W - 2 - 7) / 2 ))
  local l="${B}$1$(rep ─ "$side")"
  local m="${D}[ ${P}◆ ${D}]"
  local r="${B}$(rep ─ "$side")$2${R}"
  printf '%s%s%s%s
' "$IND" "$l" "$m" "$r"
}

# ESV fallback pool (used offline / when the daily fetch fails).
verses=(
"For I know the plans I have for you, declares the LORD, plans for welfare and not for evil, to give you a future and a hope.|Jeremiah 29:11"
"I can do all things through him who strengthens me.|Philippians 4:13"
"The LORD is my shepherd; I shall not want.|Psalm 23:1"
"Trust in the LORD with all your heart, and do not lean on your own understanding.|Proverbs 3:5"
"Be strong and courageous. Do not be frightened, and do not be dismayed, for the LORD your God is with you wherever you go.|Joshua 1:9"
"Come to me, all who labor and are heavy laden, and I will give you rest.|Matthew 11:28"
"And we know that for those who love God all things work together for good, for those who are called according to his purpose.|Romans 8:28"
"Your word is a lamp to my feet and a light to my path.|Psalm 119:105"
"But they who wait for the LORD shall renew their strength; they shall mount up with wings like eagles.|Isaiah 40:31"
"This is the day that the LORD has made; let us rejoice and be glad in it.|Psalm 118:24"
"Be still, and know that I am God.|Psalm 46:10"
"Casting all your anxieties on him, because he cares for you.|1 Peter 5:7"
"The LORD bless you and keep you; the LORD make his face to shine upon you and be gracious to you.|Numbers 6:24-25"
"Let all that you do be done in love.|1 Corinthians 16:14"
"Fear not, for I am with you; be not dismayed, for I am your God.|Isaiah 41:10"
"In the beginning was the Word, and the Word was with God, and the Word was God.|John 1:1"
)

# Verse of the day (ESV): Island's shared fetcher (Bible Gateway, cached daily; ESV pool offline).
VOTD="$HOME/.config/quickshell/island/scripts/votd.sh"
votd() { [[ -x $VOTD ]] && "$VOTD" 2>/dev/null; }

verse() {
  local text
  if [[ -n $FETCH_VERSE ]]; then text="${verses[FETCH_VERSE % ${#verses[@]}]}"
  else text=$(votd); [[ -n $text ]] || text="${verses[RANDOM % ${#verses[@]}]}"; fi
  local ref="${text##*|}"; text="\"${text%|*}\""
  local max=$(( W - 4 )) line="" len=0 n=0 first=1 word col
  local accents=("$P" "$L" "$G")
  flush() {
    if ((first)); then printf '%s  %s▌%s  %s%s\n' "$IND" "$L" "$R" "$line" "$R"; first=0
    else printf '%s     %s%s\n' "$IND" "$line" "$R"; fi
    line=""; len=0
  }
  for word in $text; do
    if (( len > 0 && len + 1 + ${#word} > max )); then flush; fi
    # longer words get an accent colour, like the reference
    if (( ${#word} > 5 )); then col="${accents[n++ % 3]}"; else col="$Wt"; fi
    (( len > 0 )) && { line+=" "; ((len++)); }
    line+="${I}${col}${word}"; (( len += ${#word} ))
  done
  [[ -n $line ]] && flush
  ref+=" ESV"
  printf '%s%*s%s— %s%s\n' "$IND" $(( W - ${#ref} - 2 )) "" "$D$I" "$ref" "$R"
}

echo
for i in "${!banner[@]}"; do center 41 "${grad[i]}${banner[i]}${R}"; done
echo
sparkles
rule ╭ ╮
echo
ffconf="$HOME/.config/fastfetch/config.fennik.jsonc"
if [[ -n $theme ]]; then
  themed="${XDG_CACHE_HOME:-$HOME/.cache}/island/fastfetch-$theme.jsonc"
  if [[ ! -s $themed || $themed -ot $ffconf || $themed -ot $pal ]]; then
    mkdir -p "${themed%/*}"
    sed -e "s/38;2;90;100;130/38;2;$(tc "$c_border")/g" -e "s/38;2;122;162;247/38;2;$(tc "$c_accent")/g" "$ffconf" >"$themed"
  fi
  ffconf=$themed
fi
# Prefer the user-local image-capable fastfetch (the distro package has no logo
# image support); fall back to PATH for machines without it.
FF_BIN="$HOME/.local/bin/fastfetch"
[ -x "$FF_BIN" ] || FF_BIN=fastfetch
"$FF_BIN" -c "$ffconf" "$@"
rule ╰ ╯
sparkles
echo
verse
echo
