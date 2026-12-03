# .bashrc

# Source global definitions
if [ -f /etc/bashrc ]; then
    . /etc/bashrc
fi
# Kiroshi fetch by default; the old Fennik wrapper is still available as ff-fennik.
if [ -x "$HOME/.local/bin/fastfetch" ]; then
    "$HOME/.local/bin/fastfetch"
elif command -v fastfetch >/dev/null 2>&1; then
    fastfetch
elif [ -x "$HOME/.config/fastfetch/fetch.sh" ]; then
    "$HOME/.config/fastfetch/fetch.sh"
fi
alias ff='fastfetch'
alias ff-fennik="$HOME/.config/fastfetch/fetch.sh"

# User specific environment
if ! [[ "$PATH" =~ "$HOME/.local/bin:$HOME/bin:" ]]; then
    PATH="$HOME/.local/bin:$HOME/bin:$PATH"
fi
export PATH

# Uncomment the following line if you don't like systemctl's auto-paging feature:
# export SYSTEMD_PAGER=

# User specific aliases and functions
if [ -d ~/.bashrc.d ]; then
    for rc in ~/.bashrc.d/*; do
        if [ -f "$rc" ]; then
            . "$rc"
        fi
    done
fi
unset rc
