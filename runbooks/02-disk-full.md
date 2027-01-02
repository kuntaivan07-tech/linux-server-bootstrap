# Runbook 02 — Disk Space Full / Inode Exhaustion

**Trigger:** Alert `DiskSpaceLow` (>80%) or `DiskSpaceCritical` (>90%).

## 1. Verify Disk Blocks AND Inodes

A Linux filesystem can report "No space left on device" even with free GBs if **inodes** are 100% full:

```bash
df -hT     # Disk space per filesystem
df -i      # Inode usage per filesystem
```

## 2. Locate Largest Directories

```bash
# Fast top-level breakdown on root partition
sudo du -xh --max-depth=1 / | sort -rh | head -n 15

# Interactive drill-down
sudo ncdu -x /
```

## 3. Common Safe Cleanups

```bash
# 1. Trim systemd journal logs safely (keep last 200 MB or 7 days)
journalctl --disk-usage
sudo journalctl --vacuum-size=200M

# 2. Clean apt package cache
sudo apt-get autoremove -y && sudo apt-get clean

# 3. Inspect Docker disk usage & prune unused images/build cache
docker system df
docker image prune -af --filter "until=168h"
```

## 4. Hidden Trap: Deleted Files Still Held Open by a Process

If `df -h` shows 100% full but `du` doesn't add up, a process is still holding an open file descriptor to a deleted log file:

```bash
sudo lsof +L1 | sort -k7 -rn | head -n 20
```

Reload or restart the owning service (`sudo systemctl reload/restart <service>`) to release the space immediately.
