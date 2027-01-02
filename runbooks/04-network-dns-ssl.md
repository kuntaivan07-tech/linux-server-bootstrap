# Runbook 04 — Network, DNS, Firewall & TLS Troubleshooting

**Trigger:** Alert `tcp:<service>`, `http:<endpoint>`, or `ssl:<domain>` failing.

## 1. Local Port & Listening Socket Check

```bash
# Confirm service is bound to expected interface (0.0.0.0 vs 127.0.0.1) and port
sudo ss -tulpn

# Check local firewall rules
sudo ufw status verbose
```

## 2. DNS Resolution Check

```bash
dig +short example.com A
dig @1.1.1.1 +short example.com A
resolvectl status
```

## 3. TCP & HTTP End-to-End Check

```bash
# Test TCP connectivity with timeout
nc -zv -w 3 example.com 443

# Trace HTTP headers, redirects, and timing
curl -sS -o /dev/null -w "HTTP %{http_code} | dns=%{time_namelookup}s connect=%{time_connect}s tls=%{time_appconnect}s total=%{time_total}s\n" https://example.com
```

## 4. TLS / SSL Certificate Inspection

```bash
echo | openssl s_client -servername example.com -connect example.com:443 2>/dev/null \
  | openssl x509 -noout -issuer -subject -dates
```

If a Let's Encrypt certificate is expiring soon:

```bash
sudo certbot renew --dry-run
sudo certbot renew && sudo systemctl reload nginx
```
