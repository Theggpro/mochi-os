#!/usr/bin/env bash
# ╭──────────────────────────────────────────────────────────╮
# │  Mochi OS — installeur                                   │
# │  Transforme une Arch Linux (ou EndeavourOS) en Mochi OS  │
# │  KDE Plasma · Catppuccin Mocha rose · gaming · dev       │
# ╰──────────────────────────────────────────────────────────╯
set -Eeuo pipefail

MOCHI_VERSION="0.1.0"
MOCHI_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
STAMP="$(date +%Y%m%d-%H%M%S)"
BACKUP_DIR="$HOME/.mochi-backup/$STAMP"

DO_GAMING=1
DO_DEV=1
DO_GPU=1
DRY_RUN=0
ASSUME_YES=0
THEME_ONLY=0

# ── Couleurs ────────────────────────────────────────────────
PINK=$'\e[38;2;245;194;231m'
MAUVE=$'\e[38;2;203;166;247m'
GREEN=$'\e[38;2;166;227;161m'
YELLOW=$'\e[38;2;249;226;175m'
RED=$'\e[38;2;243;139;168m'
GREY=$'\e[38;2;108;112;134m'
BOLD=$'\e[1m'
RESET=$'\e[0m'

say()  { printf '%s\n' "${PINK}◆${RESET} $*"; }
step() { printf '\n%s\n' "${MAUVE}${BOLD}── $* ──${RESET}"; }
ok()   { printf '%s\n' "${GREEN}✓${RESET} $*"; }
warn() { printf '%s\n' "${YELLOW}!${RESET} $*"; }
die()  { printf '%s\n' "${RED}✗ $*${RESET}" >&2; exit 1; }

# Exécute une commande, ou l'affiche seulement en mode --dry-run
run() {
  if (( DRY_RUN )); then
    printf '%s\n' "${GREY}  [dry-run] $*${RESET}"
    return 0
  fi
  "$@"
}

# Écrit stdin dans un fichier (avec sudo si le 2e argument vaut "root")
write_file() {
  local dest="$1" as="${2:-user}"
  if (( DRY_RUN )); then
    printf '%s\n' "${GREY}  [dry-run] écrire $dest${RESET}"
    cat >/dev/null
    return 0
  fi
  if [[ "$as" == root ]]; then
    sudo mkdir -p "$(dirname "$dest")"
    sudo tee "$dest" >/dev/null
  else
    mkdir -p "$(dirname "$dest")"
    cat >"$dest"
  fi
}

# Lit une liste de paquets (ignore commentaires et lignes vides)
read_pkgs() {
  sed -e 's/#.*//' -e 's/[[:space:]]//g' -e '/^$/d' "$MOCHI_DIR/packages/$1.txt"
}

# ── Aide ────────────────────────────────────────────────────
usage() {
  cat <<EOF
${PINK}${BOLD}Mochi OS${RESET} v$MOCHI_VERSION — installeur

Usage : ./install.sh [options]

  --sans-gaming       ne pas installer Steam, Lutris, MangoHud…
  --sans-dev          ne pas installer les outils de dev
  --sans-gpu          ne pas toucher aux drivers graphiques
  --theme-seulement   seulement poser les configs et le thème (aucun paquet)
  --dry-run           montrer ce qui serait fait, sans rien faire
  -y, --oui           ne pas poser de questions
  -h, --aide          afficher cette aide
EOF
}

parse_args() {
  while (( $# )); do
    case "$1" in
      --sans-gaming)     DO_GAMING=0 ;;
      --sans-dev)        DO_DEV=0 ;;
      --sans-gpu|--sans-nvidia) DO_GPU=0 ;;
      --theme-seulement) THEME_ONLY=1 ;;
      --dry-run)         DRY_RUN=1 ;;
      -y|--oui)          ASSUME_YES=1 ;;
      -h|--aide|--help)  usage; exit 0 ;;
      *) usage; die "Option inconnue : $1" ;;
    esac
    shift
  done
}

banner() {
  printf '%s' "$PINK"
  cat <<'EOF'

        .-~~~~~~~~~~-.
      .'              '.
     /    ●        ●    \       m o c h i   o s
    |   ~~    ω     ~~   |      ─────────────────
     \                  /       tout doux, base arch
      '-..__________..-'

EOF
  printf '%s' "$RESET"
}

# ── Vérifications ───────────────────────────────────────────
preflight() {
  step "Vérifications"
  (( EUID != 0 )) || die "Lance le script avec ton utilisateur normal (pas root). Il demandera sudo tout seul."
  [[ -f /etc/arch-release ]] || die "Mochi OS se pose sur Arch Linux (ou EndeavourOS). Ce système n'en est pas un."
  command -v sudo >/dev/null || die "sudo est introuvable. Installe-le : pacman -S sudo"
  command -v pacman >/dev/null || die "pacman est introuvable."
  if ! curl -fsS --max-time 8 -o /dev/null https://archlinux.org; then
    (( THEME_ONLY )) || die "Pas d'internet on dirait. Connecte-toi puis relance."
    warn "Pas d'internet, mais en mode --theme-seulement ce n'est pas grave."
  fi
  ok "Arch détecté, utilisateur : $USER"
}

confirm_plan() {
  step "Programme"
  say "Bureau KDE Plasma + thème Mochi (rose pastel)"
  say "Terminal kitty + fish + starship + fastfetch"
  (( DO_GPU ))    && say "Drivers graphiques (NVIDIA détecté automatiquement)"
  (( DO_GAMING )) && say "Gaming : Steam, Lutris, Heroic, gamemode, MangoHud, ProtonUp-Qt, Discord"
  (( DO_DEV ))    && say "Dev : VS Code, neovim, git/gh, lazygit, node, python, rust, go, docker"
  say "Tes anciennes configs seront sauvegardées dans ${BACKUP_DIR/#$HOME/\~}"
  (( DRY_RUN )) && { warn "Mode dry-run : rien ne sera modifié."; return; }
  (( ASSUME_YES )) && return
  local answer
  read -rp "$(printf '\n%s' "${PINK}On y va ? [O/n] ${RESET}")" answer
  [[ -z "$answer" || "$answer" =~ ^[OoYy] ]] || die "Annulé, rien n'a été modifié."
}

keep_sudo_alive() {
  (( DRY_RUN )) && return
  # sudo sans mot de passe (ex : lancé par l'installeur de l'ISO) : rien à entretenir
  if sudo -k -n true 2>/dev/null; then return; fi
  sudo -v
  ( while true; do sudo -n true; sleep 50; kill -0 "$$" 2>/dev/null || exit; done ) 2>/dev/null &
}

# ── pacman ──────────────────────────────────────────────────
PACMAN_FLAGS=(--needed)

setup_pacman() {
  step "Réglages de pacman"
  (( ASSUME_YES )) && PACMAN_FLAGS+=(--noconfirm)

  if ! (( DRY_RUN )) && [[ ! -f /etc/pacman.conf.avant-mochi ]]; then
    sudo cp /etc/pacman.conf /etc/pacman.conf.avant-mochi
  fi
  # couleurs, téléchargements en parallèle, et le Pac-Man qui mange les bonbons
  run sudo sed -i -e 's/^#Color/Color/' -e 's/^#ParallelDownloads/ParallelDownloads/' /etc/pacman.conf
  if ! grep -q '^ILoveCandy' /etc/pacman.conf; then
    run sudo sed -i '/^Color/a ILoveCandy' /etc/pacman.conf
  fi

  if grep -q '^\[multilib\]' /etc/pacman.conf; then
    ok "multilib déjà actif"
  else
    run sudo sed -i '/^#\[multilib\]/,/^#Include/ s/^#//' /etc/pacman.conf
    ok "multilib activé (nécessaire pour Steam)"
  fi
  run sudo pacman -Syu "${PACMAN_FLAGS[@]}"
}

pacman_install() {
  (( $# )) || return 0
  run sudo pacman -S "${PACMAN_FLAGS[@]}" "$@"
}

install_list() {
  local list="$1" pkgs
  mapfile -t pkgs < <(read_pkgs "$list")
  step "Paquets : $list (${#pkgs[@]})"
  pacman_install "${pkgs[@]}"
  ok "$list installé"
}

# ── Carte graphique ─────────────────────────────────────────
kernel_headers() {
  local k
  for k in linux linux-lts linux-zen linux-hardened; do
    pacman -Qq "$k" &>/dev/null && printf '%s-headers\n' "$k"
  done
  return 0
}

rebuild_initramfs() {
  if command -v mkinitcpio >/dev/null; then
    run sudo mkinitcpio -P
  elif command -v dracut-rebuild >/dev/null; then
    run sudo dracut-rebuild
  else
    warn "Je n'ai trouvé ni mkinitcpio ni dracut : régénère l'initramfs à la main."
  fi
}

setup_gpu() {
  step "Carte graphique"
  command -v lspci >/dev/null || pacman_install pciutils
  local gpu
  gpu="$(lspci -nn 2>/dev/null | grep -Ei 'vga|3d|display' || true)"
  printf '%s\n' "${GREY}${gpu}${RESET}"

  if grep -qi nvidia <<<"$gpu"; then
    setup_nvidia "$gpu"
  elif grep -Eqi 'amd|ati|radeon' <<<"$gpu"; then
    pacman_install mesa lib32-mesa vulkan-radeon lib32-vulkan-radeon
    ok "Drivers AMD installés"
  elif grep -qi intel <<<"$gpu"; then
    pacman_install mesa lib32-mesa vulkan-intel lib32-vulkan-intel
    ok "Drivers Intel installés"
  else
    warn "Carte graphique non reconnue, je n'installe pas de driver."
  fi
}

setup_nvidia() {
  local gpu="$1"
  # Les drivers "open" de NVIDIA demandent une carte Turing ou plus récente
  # (GTX 16xx, RTX 20xx et au-delà). Les anciennes cartes ont besoin du driver legacy.
  if grep -Eqi 'GTX (7[0-9]{2}|9[0-9]{2}|10[0-9]{2})|GT [0-9]{3,4}\b|TITAN X|Quadro [KMP][0-9]|\b(GK|GM|GP)[0-9]{3}\b' <<<"$gpu"; then
    warn "Ta NVIDIA a l'air d'être une ancienne génération (avant les GTX 16xx / RTX)."
    warn "Le driver moderne ne la gère plus : installe le driver legacy à la main (voir README, section NVIDIA)."
    return 0
  fi

  # Noyau « linux » seul → module précompilé ; autres noyaux → version DKMS
  local headers driver=(nvidia-open)
  mapfile -t headers < <(kernel_headers)
  if [[ "${headers[*]}" != "linux-headers" ]]; then
    driver=(nvidia-open-dkms "${headers[@]}")
  fi
  pacman_install "${driver[@]}" nvidia-utils lib32-nvidia-utils nvidia-settings \
                 libva-nvidia-driver egl-wayland

  write_file /etc/modprobe.d/mochi-nvidia.conf root <<'EOF'
# Mochi OS — réglages NVIDIA
options nvidia_drm modeset=1 fbdev=1
options nvidia NVreg_PreserveVideoMemoryAllocations=1
EOF

  # Le hook "kms" charge nouveau trop tôt : on le retire pour NVIDIA
  if [[ -f /etc/mkinitcpio.conf ]] && grep -Eq '^HOOKS=.*\bkms\b' /etc/mkinitcpio.conf; then
    run sudo sed -i -E '/^HOOKS=/ s/ kms\b//' /etc/mkinitcpio.conf
  fi
  rebuild_initramfs

  run sudo systemctl enable nvidia-suspend.service nvidia-hibernate.service nvidia-resume.service
  ok "Drivers NVIDIA installés (actifs au prochain redémarrage)"
}

# ── AUR ─────────────────────────────────────────────────────
install_yay() {
  step "Assistant AUR (yay)"
  if command -v yay >/dev/null; then ok "yay déjà installé"; return; fi
  pacman_install git base-devel
  if (( DRY_RUN )); then
    run git clone https://aur.archlinux.org/yay-bin.git
    run makepkg -si
    return
  fi
  local tmp
  tmp="$(mktemp -d)"
  git clone --depth 1 https://aur.archlinux.org/yay-bin.git "$tmp/yay-bin"
  (cd "$tmp/yay-bin" && makepkg -si --noconfirm)
  rm -rf "$tmp"
  ok "yay installé"
}

aur_install() {
  local list="$1" pkgs flags=(--needed --answerclean None --answerdiff None --removemake)
  (( ASSUME_YES )) && flags+=(--noconfirm)
  mapfile -t pkgs < <(read_pkgs "$list")
  (( ${#pkgs[@]} )) || return 0
  step "AUR : $list (${#pkgs[@]})"
  run yay -S "${flags[@]}" "${pkgs[@]}"
}

# ── Services & utilisateur ──────────────────────────────────
setup_services() {
  step "Services"
  # Écran de connexion
  if [[ -L /etc/systemd/system/display-manager.service ]]; then
    ok "Un écran de connexion est déjà activé, je n'y touche pas"
  else
    run sudo systemctl enable sddm.service
  fi
  # Réseau : on ne remplace pas une config systemd-networkd existante
  if systemctl is-enabled systemd-networkd.service &>/dev/null; then
    warn "systemd-networkd est actif : je laisse ton réseau tel quel."
  else
    pacman_install networkmanager
    run sudo systemctl enable NetworkManager.service
  fi
  run sudo systemctl enable bluetooth.service
  if (( DO_DEV )); then
    run sudo systemctl enable docker.socket
  fi
  ok "Services activés"
}

setup_user() {
  step "Ton compte"
  local shell
  shell="$(getent passwd "$USER" | cut -d: -f7)"
  if [[ "$shell" != */fish ]]; then
    run sudo chsh -s /usr/bin/fish "$USER"
    ok "Shell par défaut : fish"
  fi
  local g
  for g in gamemode docker; do
    if getent group "$g" >/dev/null && ! id -nG "$USER" | grep -qw "$g"; then
      run sudo usermod -aG "$g" "$USER"
      ok "Ajouté au groupe $g"
    fi
  done
  if (( DO_DEV )) && command -v rustup >/dev/null && ! rustup toolchain list 2>/dev/null | grep -q stable; then
    run rustup default stable
  fi
  if command -v papirus-folders >/dev/null; then
    run sudo papirus-folders -C pink --theme Papirus-Dark
    ok "Dossiers Papirus en rose"
  fi
}

# ── Configs & thème ─────────────────────────────────────────
# Copie un fichier du dépôt vers ton home, en sauvegardant l'ancien
deploy() {
  local src="$MOCHI_DIR/$1" dest="$2"
  if [[ -e "$dest" ]]; then
    local rel="${dest#"$HOME"/}"
    run mkdir -p "$BACKUP_DIR/$(dirname "$rel")"
    run cp -a "$dest" "$BACKUP_DIR/$rel"
  fi
  run mkdir -p "$(dirname "$dest")"
  run cp -a "$src" "$dest"
}

deploy_configs() {
  step "Configs Mochi"
  deploy config/kitty/kitty.conf           "$HOME/.config/kitty/kitty.conf"
  deploy config/fish/config.fish           "$HOME/.config/fish/config.fish"
  deploy config/starship.toml              "$HOME/.config/starship.toml"
  deploy config/fastfetch/config.jsonc     "$HOME/.config/fastfetch/config.jsonc"
  deploy config/fastfetch/mochi.txt        "$HOME/.config/fastfetch/mochi.txt"
  deploy config/MangoHud/MangoHud.conf     "$HOME/.config/MangoHud/MangoHud.conf"
  deploy kde/MochiOS.colors                "$HOME/.local/share/color-schemes/MochiOS.colors"
  deploy icons/mochi.svg                   "$HOME/.local/share/icons/mochi.svg"
  deploy bin/mochi                         "$HOME/.local/bin/mochi"
  run chmod +x "$HOME/.local/bin/mochi"

  # Fond d'écran : SVG converti en PNG 4K
  local wall_dir="$HOME/.local/share/wallpapers"
  run mkdir -p "$wall_dir"
  if command -v rsvg-convert >/dev/null; then
    run rsvg-convert -w 3840 -h 2160 "$MOCHI_DIR/wallpapers/mochi.svg" -o "$wall_dir/mochi.png"
  else
    warn "rsvg-convert absent : je garde le fond d'écran en SVG."
    run cp "$MOCHI_DIR/wallpapers/mochi.svg" "$wall_dir/mochi.svg"
  fi
  [[ -d "$BACKUP_DIR" ]] && say "Anciennes configs sauvegardées dans $BACKUP_DIR"
  ok "Configs posées"
}

setup_sddm() {
  step "Écran de connexion"
  local wall="$HOME/.local/share/wallpapers/mochi.png"
  if [[ ! -f "$wall" ]] && ! (( DRY_RUN )); then
    warn "Pas de fond d'écran PNG, je laisse SDDM par défaut."
    return
  fi
  run sudo install -Dm644 "$wall" /usr/share/wallpapers/mochi/mochi.png
  write_file /etc/sddm.conf.d/10-mochi.conf root <<'EOF'
[Theme]
Current=breeze
CursorTheme=catppuccin-mocha-pink-cursors
EOF
  if [[ -d /usr/share/sddm/themes/breeze ]] || (( DRY_RUN )); then
    write_file /usr/share/sddm/themes/breeze/theme.conf.user root <<'EOF'
[General]
type=image
background=/usr/share/wallpapers/mochi/mochi.png
EOF
  fi
  ok "Écran de connexion aux couleurs Mochi"
}

in_plasma_session() {
  [[ "${XDG_CURRENT_DESKTOP:-}" == *KDE* ]] && pgrep -x plasmashell >/dev/null
}

apply_theme() {
  step "Thème du bureau"
  if in_plasma_session; then
    run "$HOME/.local/bin/mochi" theme
    ok "Thème appliqué"
  else
    # Pas dans Plasma (ex : install depuis un TTY) → le thème s'appliquera
    # tout seul à la première connexion, puis ce lanceur se supprimera.
    write_file "$HOME/.config/autostart/mochi-premier-demarrage.desktop" <<EOF
[Desktop Entry]
Type=Application
Name=Mochi OS — premier démarrage
Exec=$HOME/.local/bin/mochi theme --premier-demarrage
OnlyShowIn=KDE;
X-KDE-autostart-phase=2
NoDisplay=true
EOF
    ok "Le thème s'appliquera à ta première connexion dans Plasma"
  fi
}

finish() {
  printf '\n%s\n' "${PINK}${BOLD}  ✿ Mochi OS est prêt ✿${RESET}"
  if (( THEME_ONLY )); then
    say "Ouvre un nouveau terminal kitty pour voir le résultat."
  else
    say "Redémarre pour finir : ${BOLD}sudo reboot${RESET}"
  fi
  say "Commande utile : ${BOLD}mochi aide${RESET}"
}

on_error() {
  printf '\n%s\n' "${RED}✗ Oups, ça a coincé à la ligne $1.${RESET}" >&2
  printf '%s\n' "  Tu peux relancer le script : il reprend sans tout réinstaller." >&2
}

# ── Programme principal ─────────────────────────────────────
main() {
  parse_args "$@"
  trap 'on_error $LINENO' ERR

  banner
  preflight

  if (( THEME_ONLY )); then
    deploy_configs
    apply_theme
    finish
    return
  fi

  confirm_plan
  keep_sudo_alive
  setup_pacman
  install_list base
  if (( DO_GPU )); then setup_gpu; fi            # avant Steam pour choisir le bon driver Vulkan
  if (( DO_GAMING )); then install_list gaming; fi
  if (( DO_DEV )); then install_list dev; fi
  install_yay
  aur_install aur-base
  if (( DO_GAMING )); then aur_install aur-gaming; fi
  if (( DO_DEV )); then aur_install aur-dev; fi
  setup_services
  setup_user
  deploy_configs
  setup_sddm
  apply_theme
  finish
}

main "$@"
