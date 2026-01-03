# Quick Fix for Let's Encrypt Error

## Problem
The email server is crashing because Let's Encrypt can't verify your domain. This happens when DNS hasn't propagated yet.

**Error:** `Cannot find a valid DOMAIN for '/etc/letsencrypt/live/<DOMAIN>/'`

---

## Solution: Use Self-Signed Certificates (Temporary)

Run these commands on your VM:

```bash
# Stop the containers
docker-compose down

# Switch to self-signed certificates
sed -i 's/SSL_TYPE=letsencrypt/SSL_TYPE=self-signed/' .env

# Restart
docker-compose up -d

# Check status
docker-compose ps
```

---

## Verify DNS First (Optional)

Before making changes, check if your DNS is configured:

```bash
dig A mail.dewdroplabs.com +short
```

- **If it returns `34.69.161.8`**: Your DNS is ready! Wait a bit longer and try restarting.
- **If it returns nothing or wrong IP**: DNS isn't configured or hasn't propagated yet.

---

## After DNS Propagates

Once your DNS is fully propagated (check with `dig` command above), you can switch back to Let's Encrypt:

```bash
# Stop containers
docker-compose down

# Switch back to Let's Encrypt
sed -i 's/SSL_TYPE=self-signed/SSL_TYPE=letsencrypt/' .env

# Restart
docker-compose up -d
```

---

## Continue After Fix

Once the containers are running with self-signed certificates:

1. **Get DKIM key:**
   ```bash
   docker exec mailserver cat /tmp/docker-mailserver/opendkim/keys/dewdroplabs.com/mail.txt
   ```

2. **Add DKIM to DNS** (TXT record: `mail._domainkey`)

3. **Access webmail:** http://34.69.161.8:8080
   - Username: `isaac@dewdroplabs.com`
   - Password: `Password22.`

4. **Test sending/receiving emails**

---

## Important Notes

- Self-signed certificates work fine for testing
- Your browser will show a security warning (this is normal with self-signed)
- Email clients may complain about the certificate (accept it)
- Once DNS propagates, switch to Let's Encrypt for valid certificates
- The server functionality is exactly the same with either certificate type
