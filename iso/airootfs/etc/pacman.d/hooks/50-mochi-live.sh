#!/usr/bin/env bash
# remove from airootfs!
# Lancé une seule fois pendant la construction de l'ISO, puis supprimé.
# (On active les services ici plutôt qu'avec des liens symboliques dans
#  airootfs, qui ne survivent pas à un passage par Windows ou par Git.)
set -e

systemctl enable sddm.service NetworkManager.service bluetooth.service \
                 pacman-init.service systemd-timesyncd.service
systemctl enable vboxservice.service 2>/dev/null || true

# Pas de montage automatique des partitions du disque dur dans la session live
mkdir -p /etc/systemd/system-generators
ln -sf /dev/null /etc/systemd/system-generators/systemd-gpt-auto-generator

ln -sf /usr/share/zoneinfo/Europe/Paris /etc/localtime

# Identité du système
if [[ -f /usr/share/mochi-os/branding/os-release ]]; then
    rm -f /etc/os-release
    cp /usr/share/mochi-os/branding/os-release /etc/os-release
fi
