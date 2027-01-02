#!/usr/bin/env bash
# Standalone idempotent Ubuntu/Debian server hardening script (no Ansible required).
# Usage: sudo OPS_USER=ops SSH_PUB_KEY="ssh-ed25519 AAAA..." bash scripts/bootstrap-ubuntu.sh
set -euo pipefail

OPS_USER="${OPS_USER:-ops}"
SSH_PORT="${SSH_PORT:-22}"
TIMEZONE="${TIMEZONE:-Europe/Warsaw}"
SSH_PUB_KEY="${SSH_PUB_KEY:-}"

if [[ $EUID -ne 0 ]]; then
  echo "Error: run this script as root (sudo)." >&2
  exit 1
fi

echo "==> [1/6] Updating packages & installing baseline ops tools"
export DEBIAN_FRONTEND=noninteractive
apt-get update -qq
apt-get install -y -qq curl git htop jq ncdu ufw fail2ban unattended-upgrades logrotate ca-certificates

echo "==> [2/6] Setting timezone to ${TIMEZONE}"
timedatectl set-timezone "${TIMEZONE}" || true

echo "==> [3/6] Ensuring non-root sudo user '${OPS_USER}'"
if ! id -u "${OPS_USER}" >/dev/null 2>&1; then
  useradd -m -s /bin/bash -G sudo "${OPS_USER}"
fi

if [[ -n "${SSH_PUB_KEY}" ]]; then
  install -d -m 700 -o "${OPS_USER}" -g "${OPS_USER}" "/home/${OPS_USER}/.ssh"
  AUTH_FILE="/home/${OPS_USER}/.ssh/authorized_keys"
  touch "${AUTH_FILE}"
  grep -qxF "${SSH_PUB_KEY}" "${AUTH_FILE}" || echo "${SSH_PUB_KEY}" >> "${AUTH_FILE}"
  chown "${OPS_USER}:${OPS_USER}" "${AUTH_FILE}"
  chmod 600 "${AUTH_FILE}"

  echo "==> [4/6] Applying SSH hardening (key-only auth, no root login)"
  cat >/etc/ssh/sshd_config.d/99-hardening.conf <<EOF
Port ${SSH_PORT}
PermitRootLogin no
PasswordAuthentication no
KbdInteractiveAuthentication no
PubkeyAuthentication yes
MaxAuthTries 3
X11Forwarding no
EOF
  sshd -t
  systemctl reload ssh || systemctl reload sshd
else
  echo "==> [4/6] Skipping SSH password lock (SSH_PUB_KEY not provided — prevents lockout)"
fi

echo "==> [5/6] Configuring UFW firewall & Fail2ban"
ufw default deny incoming
ufw default allow outgoing
ufw allow "${SSH_PORT}/tcp"
ufw allow 80/tcp
ufw allow 443/tcp
ufw --force enable

cat >/etc/fail2ban/jail.local <<EOF
[DEFAULT]
bantime  = 1h
findtime = 10m
maxretry = 5
backend  = systemd

[sshd]
enabled = true
port    = ${SSH_PORT}
EOF
systemctl enable --now fail2ban
systemctl restart fail2ban

echo "==> [6/6] Enabling unattended security upgrades"
cat >/etc/apt/apt.conf.d/20auto-upgrades <<'EOF'
APT::Periodic::Update-Package-Lists "1";
APT::Periodic::Unattended-Upgrade "1";
APT::Periodic::AutocleanInterval "7";
EOF

echo "Done! Server baseline hardening complete."
