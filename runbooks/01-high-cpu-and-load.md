# Runbook 01 — High CPU Usage & Load Average

**Trigger:** Alert `HighCpuUsage` (>85%) or `HighSystemLoad` (Load Average / cores > 2.0).

## 1. Quick Triage (first 2 minutes)

```bash
# Check uptime, load averages (1m / 5m / 15m), and CPU cores
uptime
nproc

# Live interactive process view sorted by CPU
htop   # or: top -o %CPU

# Non-interactive top 15 CPU consumers
ps -eo pid,ppid,user,%cpu,%mem,etime,cmd --sort=-%cpu | head -n 16
```

## 2. Distinguish CPU-bound vs. I/O-wait Load

High Load Average with low user CPU often means **disk I/O bottleneck** (`wa` in `top`), not computation:

```bash
vmstat 1 5        # Watch 'us', 'sy', 'id', 'wa' (I/O wait)
iostat -xz 1 3    # Check %util and await on block devices
```

## 3. Inspect Offending Service / Container

```bash
# If a systemd service is spiking:
systemctl status <service>
journalctl -u <service> --since "15 minutes ago" --no-pager | tail -n 80

# If Docker is running on the host:
docker stats --no-stream
```

## 4. Mitigation & Escalation

1. Check for runaway cron jobs, stuck workers, or sudden traffic spikes (`ss -s`, Nginx access log rate).
2. If a known non-critical batch job caused the spike, `renice` or gracefully restart the unit:
   ```bash
   sudo systemctl restart <service>
   ```
3. Document root cause, duration, and follow-up action in the incident ticket.
