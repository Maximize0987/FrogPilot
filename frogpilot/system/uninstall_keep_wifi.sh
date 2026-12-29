#!/usr/bin/bash

# Installed as /data/continue.sh by uninstall_frogpilot(), so AGNOS runs it on the next boot in place of FrogPilot.
# Erases /data like the AGNOS reset does, but leaves the saved Wi-Fi networks where NetworkManager reads them.
# This file is removed last, so an interrupted erase starts over on the next boot.

DATA="/data"

function leftovers {
  # /data/media can be a mount point, so only its contents count
  sudo find "$DATA" -mindepth 1 -maxdepth 1 ! -name continue.sh ! -name etc ! -name lost+found ! -name media
  sudo find "$DATA/etc" -mindepth 1 -maxdepth 1 ! -name NetworkManager
  sudo find "$DATA/etc/NetworkManager" -mindepth 1 -maxdepth 1 ! -name system-connections
  [ -d "$DATA/media" ] && sudo find "$DATA/media" -mindepth 1 -maxdepth 1 ! -name lost+found
}

function erase {
  cd /

  leftovers 2> /dev/null | while IFS= read -r path; do
    sudo rm -rf --one-file-system -- "$path"
  done

  # Fall back to the full AGNOS reset if anything could not be erased
  if [ -n "$(leftovers 2> /dev/null)" ]; then
    touch "$DATA/__system_reset__"
  fi
  sync

  sudo rm -f "$DATA/continue.sh"
  sync

  sudo reboot
  exit
}

erase
