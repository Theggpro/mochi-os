#!/usr/bin/env bash
# shellcheck disable=SC2034
# Profil archiso de Mochi OS (basé sur le profil « releng » d'Arch Linux)

iso_name="mochi-os"
iso_label="MOCHI_$(date --date="@${SOURCE_DATE_EPOCH:-$(date +%s)}" +%Y%m)"
iso_publisher="Mochi OS"
iso_application="Mochi OS Live"
iso_version="$(date --date="@${SOURCE_DATE_EPOCH:-$(date +%s)}" +%Y.%m.%d)"
install_dir="mochi"
buildmodes=('iso')
bootmodes=('bios.syslinux'
           'uefi.systemd-boot')
pacman_conf="pacman.conf"
airootfs_image_type="squashfs"
# zstd : un peu plus gros que xz, mais l'ISO se construit et démarre bien plus vite
airootfs_image_tool_options=('-comp' 'zstd' '-Xcompression-level' '15' '-b' '1M')
file_permissions=(
  ["/etc/shadow"]="0:0:400"
  ["/etc/gshadow"]="0:0:400"
  ["/etc/sudoers.d/"]="0:0:750"
  ["/etc/sudoers.d/00-mochi-live"]="0:0:440"
  ["/usr/local/bin/mochi-installer"]="0:0:755"
  ["/usr/share/mochi-os/install.sh"]="0:0:755"
  ["/usr/share/mochi-os/bin/mochi"]="0:0:755"
  ["/etc/skel/.local/bin/mochi"]="0:0:755"
  ["/etc/skel/Desktop/installer-mochi-os.desktop"]="0:0:755"
)
