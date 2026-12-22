# Linux text console (tty1-tty6)

# --- 16-colour palette for the ttys (does nothing in graphical terminals) ---
paleta() {
  [[ $TERM == linux && -t 1 ]] || return 0
  local -a c; local i
  # Order: black(bg) red green yellow blue magenta cyan white(text), then the 8 bright ones
  case $1 in
    onelight)   c=(fafafa e45649 50a14f c18401 4078f2 a626a4 0184bc 383a42
                   a0a1a7 ca1243 3b8039 986801 2a5bd0 7f1d7d 01658f 1e1f24) ;;
    onegris)    c=(c8c9cc a8201a 2a6b2a 7a5200 1f4fb8 861a84 005f80 2b2d33
                   5c5e66 8f0d30 1f5220 5f3f00 163a8c 651264 004a64 111216) ;;
    onedark)    c=(282c34 e06c75 98c379 e5c07b 61afef c678dd 56b6c2 abb2bf
                   7f848e ff7b86 b5e890 ffd68a 8cc8ff e29bf5 7fdbe6 ffffff) ;;
    gruvbox)    c=(282828 cc241d 98971a d79921 458588 b16286 689d6a a89984
                   928374 fb4934 b8bb26 fabd2f 83a598 d3869b 8ec07c ebdbb2) ;;
    dracula)    c=(21222c ff5555 50fa7b f1fa8c bd93f9 ff79c6 8be9fd f8f8f2
                   6272a4 ff6e6e 69ff94 ffffa5 d6acff ff92df a4ffff ffffff) ;;
    nord)       c=(2e3440 bf616a a3be8c ebcb8b 81a1c1 b48ead 88c0d0 e5e9f0
                   4c566a bf616a a3be8c ebcb8b 81a1c1 b48ead 8fbcbb eceff4) ;;
    catppuccin) c=(1e1e2e f38ba8 a6e3a1 f9e2af 89b4fa f5c2e7 94e2d5 bac2de
                   585b70 f38ba8 a6e3a1 f9e2af 89b4fa f5c2e7 94e2d5 a6adc8) ;;
    tokyonight) c=(1a1b26 f7768e 9ece6a e0af68 7aa2f7 bb9af7 7dcfff a9b1d6
                   565f89 f7768e 9ece6a e0af68 7aa2f7 bb9af7 7dcfff c0caf5) ;;
    monokai)    c=(272822 f92672 a6e22e f4bf75 66d9ef ae81ff a1efe4 f8f8f2
                   75715e f92672 a6e22e f4bf75 66d9ef ae81ff a1efe4 f9f8f5) ;;
    solarized)  c=(002b36 dc322f 859900 b58900 268bd2 d33682 2aa198 93a1a1
                   586e75 cb4b16 859900 b58900 268bd2 6c71c4 2aa198 fdf6e3) ;;
    everforest) c=(2d353b e67e80 a7c080 dbbc7f 7fbbb3 d699b6 83c092 d3c6aa
                   859289 e67e80 a7c080 dbbc7f 7fbbb3 d699b6 83c092 fdf6e3) ;;
    kanagawa)   c=(1f1f28 c34043 76946a c0a36e 7e9cd8 957fb8 6a9589 c8c093
                   727169 e82424 98bb6c e6c384 7fb4ca 938aa9 7aa89f dcd7ba) ;;
    rosepine)   c=(191724 eb6f92 31748f f6c177 9ccfd8 c4a7e7 ebbcba e0def4
                   6e6a86 eb6f92 31748f f6c177 9ccfd8 c4a7e7 ebbcba e0def4) ;;
    reset)      printf '\e]R'; clear; return ;;
    *)          echo "Ús: paleta onelight|onegris|onedark|gruvbox|dracula|nord|catppuccin|tokyonight|monokai|solarized|everforest|kanagawa|rosepine|reset"; return 1 ;;
  esac
  for i in {1..16}; do printf '\e]P%X%s' $((i-1)) ${c[i]}; done
  clear
}
[[ -o login ]] && paleta onedark   # on logging in to the tty (not in zsh shells opened inside it)

# --- Claude Code: dark theme only in the ttys (elsewhere, the one in settings.json) ---
[[ $TERM == linux ]] && alias claude="claude --settings '{\"theme\":\"dark-ansi\"}'"
