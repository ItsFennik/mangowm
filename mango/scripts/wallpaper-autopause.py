#!/usr/bin/env python3
"""Pause the mpvpaper video wallpaper on each monitor while a window is visible on that monitor.

A playing video makes Mango redraw (and re-blur) the screen every frame and keeps the NVIDIA
card in P2. Paused, Mango goes idle and the GPU can drop to P8. Monitors are handled
separately: an empty monitor keeps playing while the other one has windows.

wallpaper-set.sh starts one mpvpaper per output with an IPC socket at
$XDG_RUNTIME_DIR/mpvpaper-<output>.sock (mpvpaper-ALL.sock = one instance on every output).
Started from ~/.config/mango/modules/startup.conf.
"""
import glob, json, os, re, socket, subprocess, threading, time

RUN = os.environ.get("XDG_RUNTIME_DIR", f"/run/user/{os.getuid()}")
IGNORE_TITLE = re.compile(r"^notificationtoasts_")  # Steam toasts (global, no focus)

lock = threading.Lock()
last = {}  # socket path -> (paused, socket identity)


def covered_outputs():
    """Monitors with a visible window, or None if Mango couldn't be asked."""
    try:
        out = subprocess.run(["mmsg", "get", "all-clients"], capture_output=True, text=True, timeout=2).stdout
        clients = json.loads(out).get("clients", [])
    except Exception:
        return None
    return {
        c.get("monitor")
        for c in clients
        if c.get("is_visible") and not c.get("is_minimized") and not IGNORE_TITLE.match(c.get("title") or "")
    }


def send_pause(sock: str, pause: bool) -> bool:
    try:
        with socket.socket(socket.AF_UNIX, socket.SOCK_STREAM) as s:
            s.settimeout(1)
            s.connect(sock)
            s.sendall((json.dumps({"command": ["set_property", "pause", pause]}) + "\n").encode())
        return True
    except OSError:
        return False


def sock_id(path):
    try:
        st = os.stat(path)
        return (st.st_ino, st.st_mtime_ns)
    except OSError:
        return None


def apply():
    with lock:
        cov = covered_outputs()
        if cov is None:
            return
        socks = glob.glob(os.path.join(RUN, "mpvpaper-*.sock"))
        for gone in set(last) - set(socks):
            del last[gone]
        for sock in socks:
            out = os.path.basename(sock)[len("mpvpaper-"):-len(".sock")]
            want = bool(cov) if out == "ALL" else out in cov
            sid = sock_id(sock)
            if sid is None:
                continue
            if last.get(sock) != (want, sid) and send_pause(sock, want):
                last[sock] = (want, sid)


def watch(stream: str):
    while True:
        try:
            p = subprocess.Popen(["mmsg", "watch", stream], stdout=subprocess.PIPE, text=True)
            for _ in p.stdout:
                apply()
        except Exception:
            pass
        time.sleep(1)  # mango restarting / not up yet


def socket_poll():
    # Catches a new mpvpaper (wallpaper changed) that starts out playing.
    while True:
        apply()
        time.sleep(2)


if __name__ == "__main__":
    for s in ("all-clients", "all-tags"):
        threading.Thread(target=watch, args=(s,), daemon=True).start()
    socket_poll()
