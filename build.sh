#!/usr/bin/env bash
# ╭──────────────────────────────────────────────────────────╮
# │  build.sh — construit l'ISO de Mochi OS                  │
# │  À lancer sur Arch Linux (PC, WSL ou conteneur Docker)   │
# │  Résultat : out/mochi-os-AAAA.MM.JJ-x86_64.iso           │
# ╰──────────────────────────────────────────────────────────╯
set -Eeuo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
OUT="${MOCHI_OUT:-$ROOT/out}"
WORK="${MOCHI_WORK:-/var/tmp/mochi-build}"

PINK=$'\e[38;2;245;194;231m'; GREEN=$'\e[38;2;166;227;161m'; RED=$'\e[38;2;243;139;168m'; RESET=$'\e[0m'
say() { printf '%s\n' "${PINK}◆${RESET} $*"; }
die() { printf '%s\n' "${RED}✗ $*${RESET}" >&2; exit 1; }

[[ -f /etc/arch-release ]] || die "Il faut construire l'ISO depuis Arch Linux (un PC sous Arch, WSL Arch, ou le conteneur Docker archlinux). Voir le README."
if (( EUID != 0 )); then exec sudo --preserve-env=MOCHI_OUT,MOCHI_WORK "$0" "$@"; fi

# ── Outils ──────────────────────────────────────────────────
if [[ ! -s /etc/pacman.d/gnupg/pubring.gpg && ! -s /etc/pacman.d/gnupg/pubring.kbx ]]; then
  say "Initialisation du trousseau pacman…"
  pacman-key --init
  pacman-key --populate archlinux
fi
say "Installation des outils de construction…"
pacman -Syu --needed --noconfirm archiso librsvg

# ── Assemblage du profil ────────────────────────────────────
say "Assemblage du profil Mochi…"
rm -rf "$WORK"
P="$WORK/profile"
A="$P/airootfs"
S="$A/etc/skel"
mkdir -p "$WORK"
cp -r "$ROOT/iso" "$P"

# Le projet complet, pour l'installeur (copié ensuite sur le disque installé)
mkdir -p "$A/usr/share/mochi-os"
cp -r "$ROOT"/{install.sh,bin,config,kde,icons,wallpapers,packages,branding,README.md} "$A/usr/share/mochi-os/"

# Configs Mochi pour l'utilisateur live
install -Dm644 "$ROOT/config/kitty/kitty.conf"         "$S/.config/kitty/kitty.conf"
install -Dm644 "$ROOT/config/fish/config.fish"         "$S/.config/fish/config.fish"
install -Dm644 "$ROOT/config/starship.toml"            "$S/.config/starship.toml"
install -Dm644 "$ROOT/config/fastfetch/config.jsonc"   "$S/.config/fastfetch/config.jsonc"
install -Dm644 "$ROOT/config/fastfetch/mochi.txt"      "$S/.config/fastfetch/mochi.txt"
install -Dm644 "$ROOT/config/MangoHud/MangoHud.conf"   "$S/.config/MangoHud/MangoHud.conf"
install -Dm644 "$ROOT/kde/MochiOS.colors"              "$S/.local/share/color-schemes/MochiOS.colors"
install -Dm644 "$ROOT/icons/mochi.svg"                 "$S/.local/share/icons/mochi.svg"
install -Dm755 "$ROOT/bin/mochi"                       "$S/.local/bin/mochi"
install -Dm644 "$ROOT/icons/mochi.svg"                 "$A/usr/share/icons/hicolor/scalable/apps/mochi.svg"

# Images
say "Rendu des images…"
mkdir -p "$A/usr/share/wallpapers/mochi" "$S/.local/share/wallpapers"
rsvg-convert -w 3840 -h 2160 "$ROOT/wallpapers/mochi.svg" -o "$A/usr/share/wallpapers/mochi/mochi.png"
rsvg-convert -w 1920 -h 1080 "$ROOT/wallpapers/mochi.svg" -o "$A/usr/share/wallpapers/mochi/mochi-1080.png"
ln -sf /usr/share/wallpapers/mochi/mochi.png "$S/.local/share/wallpapers/mochi.png"
rsvg-convert -w 640 -h 480 "$ROOT/branding/splash.svg" -o "$P/syslinux/splash.png"

# Fins de ligne Windows → Linux (si le dossier est passé par Windows)
{ grep -rlI $'\r' "$P" 2>/dev/null || true; } | xargs -r sed -i 's/\r$//'

# ── Construction ────────────────────────────────────────────
say "Construction de l'ISO (10 à 30 minutes)…"
mkdir -p "$OUT"
mkarchiso -v -r -w "$WORK/work" -o "$OUT" "$P"

cd "$OUT"
ISO="$(ls -t mochi-os-*.iso | head -n1)"
sha256sum "$ISO" > "$ISO.sha256"
if [[ -n "${SUDO_UID:-}" ]]; then chown -R "$SUDO_UID:$SUDO_GID" "$OUT"; fi
rm -rf "$WORK"

printf '\n%s\n' "${GREEN}✓ ISO prête : $OUT/$ISO ($(du -h "$ISO" | cut -f1))${RESET}"
say "Copie-la sur une clé USB avec Ventoy, Rufus (mode DD) ou balenaEtcher."
