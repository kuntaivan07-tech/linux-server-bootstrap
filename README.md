# linux-server-bootstrap

[![CI](https://github.com/kuntaivan07-tech/linux-server-bootstrap/actions/workflows/ci.yml/badge.svg)](https://github.com/kuntaivan07-tech/linux-server-bootstrap/actions/workflows/ci.yml)

My starter kit for setting up a fresh Ubuntu/Debian VPS and keeping troubleshooting notes handy.

## What it configures

- Installs basic tools (`htop`, `ncdu`, `jq`, `ufw`, `fail2ban`, `logrotate`, `unattended-upgrades`).
- Creates a non-root `ops` user with `sudo` and installs your SSH public key.
- Hardens SSH (`/etc/ssh/sshd_config.d/99-hardening.conf` — disables root login and password auth, checks syntax with `sshd -t` before reloading).
- Enables UFW firewall (deny incoming by default, allow 22/80/443) and Fail2ban for SSH.
- Enables automatic security updates and optionally installs Docker.

## Usage

With Ansible:

```bash
cp ansible/inventory.example.ini ansible/inventory.ini
# edit inventory.ini and ansible/group_vars/all.yml (put your SSH public key)

ansible-playbook -i ansible/inventory.ini ansible/playbook.yml --check --diff
ansible-playbook -i ansible/inventory.ini ansible/playbook.yml
```

Or standalone Bash script on a single server:

```bash
sudo OPS_USER=ops SSH_PUB_KEY="ssh-ed25519 AAAA..." bash scripts/bootstrap-ubuntu.sh
```

## Runbooks

Short checklists in `runbooks/` for common server issues:

- `01-high-cpu-and-load.md` — CPU vs I/O wait triage
- `02-disk-full.md` — `df -h`, `df -i` (inodes), `du`/`ncdu`, and `lsof +L1`
- `03-service-down.md` — `systemctl`, `journalctl`, and OOM killer checks
- `04-network-dns-ssl.md` — `ss`, `ufw`, `dig`, `curl`, and OpenSSL cert dates

## Validation

```bash
bash -n scripts/bootstrap-ubuntu.sh
python scripts/validate.py
```
