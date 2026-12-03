# Kiroshi prompt — individual dotfile. Source it from ~/.zshrc:
#   source ~/dotfiles/kiroshi/zsh/kiroshi.zsh
setopt PROMPT_SUBST

PROMPT='%F{#6e9bff}%n%F{#a998bf}@%m%f %F{#f0e6fa}%~%f %F{#ff5fa8}❯%f '
RPROMPT='%F{#65577a}%D{%H:%M}%f'

# Optional: match the block cursor in the reference.
# (kitty handles cursor shape; this is only for shells that honor it.)
KEYTIMEOUT=1
