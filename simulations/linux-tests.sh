#!/usr/bin/env bash
set -euo pipefail

if [[ $EUID -ne 0 ]]; then
  echo "Run as root: sudo bash $0 <test>"
  exit 1
fi

case "${1:-}" in
  new-admin)
    id soc_test >/dev/null 2>&1 || useradd -m -s /bin/bash soc_test
    usermod -aG sudo soc_test
    ;;
  fim)
    echo "mallory,99999" >> /srv/sensitive/payroll.csv
    ;;
  sudoers)
    echo "soc_test ALL=(ALL) NOPASSWD:ALL" > /etc/sudoers.d/99-soc-test
    chmod 440 /etc/sudoers.d/99-soc-test
    ;;
  cleanup)
    rm -f /etc/sudoers.d/99-soc-test
    id soc_test >/dev/null 2>&1 && userdel -r soc_test
    printf 'employee,salary\nalice,12000\nbob,11000\n' > /srv/sensitive/payroll.csv
    ;;
  *)
    echo "Usage: $0 {new-admin|fim|sudoers|cleanup}"
    exit 1
    ;;
esac
