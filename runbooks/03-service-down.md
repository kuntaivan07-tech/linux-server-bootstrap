# Runbook 03 — Systemd Service Down / OOM Kill

**Trigger:** Alert `systemd:<service>` inactive/failed or `HostOomKillDetected`.

## 1. Inspect Unit Status & Recent Logs

```bash
systemctl status <service> --no-pager -l
journalctl -u <service> -n 100 --no-pager
```

## 2. Check for Linux Kernel OOM Killer

If a process died abruptly with `SIGKILL` (`status=9/KILL`), check kernel ring buffer:

```bash
dmesg -T | grep -i -E "oom|killed process" | tail -n 20
free -h
```

## 3. Validate Config Before Restarting

```bash
# Examples:
sudo nginx -t
sudo sshd -t
```

## 4. Restart & Verify Recovery

```bash
sudo systemctl restart <service>
systemctl is-active <service>

# Verify the service is actually listening on its expected port
sudo ss -tulpn | grep -i <service>
```

If the service enters a crash loop (`Restart=on-failure` hitting `StartLimitBurst`), stop restarting blindly, capture full logs (`journalctl -u <service> --since "1 hour ago" > /tmp/incident.log`), and escalate with evidence.
