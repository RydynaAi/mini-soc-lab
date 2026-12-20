#!/usr/bin/env bash
set -euo pipefail

if [[ $EUID -ne 0 ]]; then
  echo "Run as root: sudo bash $0"
  exit 1
fi

REAL_SSH_PORT=2200
COWRIE_VERSION=3.1.3
COWRIE_HOME=/home/cowrie/honeypot

export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get install -y python3-venv python3-dev libssl-dev libffi-dev build-essential iptables iptables-persistent

printf 'Port %s\n' "$REAL_SSH_PORT" > /etc/ssh/sshd_config.d/10-soc-lab.conf
systemctl disable --now ssh.socket 2>/dev/null || true
systemctl enable ssh.service
systemctl restart ssh.service

id cowrie >/dev/null 2>&1 || adduser --disabled-password --gecos "" cowrie

sudo -u cowrie -H bash -c "
  set -euo pipefail
  mkdir -p $COWRIE_HOME && cd $COWRIE_HOME
  python3 -m venv cowrie-env
  cowrie-env/bin/python -m pip install --upgrade pip
  cowrie-env/bin/python -m pip install cowrie==$COWRIE_VERSION
  [ -f etc/cowrie.cfg ] || cowrie-env/bin/cowrie init
  sed -i 's/^hostname = .*/hostname = srv-db01/' etc/cowrie.cfg
  mkdir -p var/log/cowrie var/lib/cowrie
"

cat > /etc/systemd/system/cowrie.service <<EOF
[Unit]
Description=Cowrie SSH Honeypot
After=network.target

[Service]
Type=simple
User=cowrie
Group=cowrie
WorkingDirectory=$COWRIE_HOME
Environment=COWRIE_STDOUT=yes
ExecStart=$COWRIE_HOME/cowrie-env/bin/cowrie start
Restart=on-failure

[Install]
WantedBy=multi-user.target
EOF

systemctl daemon-reload
systemctl enable --now cowrie

iptables -t nat -C PREROUTING -p tcp --dport 22 -j REDIRECT --to-port 2222 2>/dev/null || \
  iptables -t nat -A PREROUTING -p tcp --dport 22 -j REDIRECT --to-port 2222
netfilter-persistent save

sleep 5
ss -tlnp | grep -E ":(22|2200|2222)\b" || true
echo "Real SSH is now on port $REAL_SSH_PORT. Port 22 is the honeypot."
