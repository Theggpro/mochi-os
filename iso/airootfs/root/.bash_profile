# Mochi OS : l'installeur se lance tout seul sur le premier écran
[[ -f ~/.bashrc ]] && . ~/.bashrc
if [[ "$(tty)" == /dev/tty1 && -z "${MOCHI_INSTALLER_STARTED:-}" ]]; then
  export MOCHI_INSTALLER_STARTED=1
  # Laisse au réseau filaire quelques secondes pour se connecter
  for _ in $(seq 1 10); do nmcli -t networking connectivity 2>/dev/null | grep -q full && break; sleep 1; done
  mochi-installer
fi
