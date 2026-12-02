#!/bin/bash
# Pre-read Helium's binaries + profile into the page cache at login so the first
# launch after boot is as fast as a warm one. (Replaces librewolf-preload.sh.)
# Costs nothing permanent: page cache is reclaimable, no process stays running.
# Skips per-site storage and caches (Service Worker, IndexedDB, …) — not read at startup.
P="$HOME/.config/net.imput.helium"
find /opt/helium "$P" \
  \( -name 'Service Worker' -o -name IndexedDB -o -name 'File System' -o -name blob_storage \
     -o -name WebStorage -o -name 'Code Cache' -o -name 'Crash Reports' -o -name 'Webstore Downloads' \
     -o -name '*_crx_cache' -o -name 'optimization_guide_*' -o -name 'Singleton*' \) -prune \
  -o -type f -print0 \
  | xargs -0 -P4 cat >/dev/null 2>&1
