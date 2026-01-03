# DNS Configuration for dewdroplabs.com

> [!IMPORTANT]
> You **MUST** configure these DNS records before starting the email server, or SSL certificates will fail to generate and emails won't be delivered properly.

## Required DNS Records

### 1. A Record (for mail subdomain)
Points your mail subdomain to your GCP server's public IP.

```
Type: A
Name: mail
Value: YOUR_GCP_PUBLIC_IP
TTL: 3600
```

**Example:**
```
mail.dewdroplabs.com → 34.123.45.67
```

---

### 2. MX Record (Mail Exchange)
Tells other mail servers where to deliver emails for your domain.

```
Type: MX
Name: @
Value: mail.dewdroplabs.com
Priority: 10
TTL: 3600
```

**What this means:** Emails sent to `you@dewdroplabs.com` will be delivered to `mail.dewdroplabs.com`

---

### 3. SPF Record (Sender Policy Framework)
Prevents email spoofing by defining which servers can send email from your domain.

```
Type: TXT
Name: @
Value: v=spf1 mx ~all
TTL: 3600
```

**What this means:**
- `v=spf1` - SPF version 1
- `mx` - Allow servers listed in MX records to send email
- `~all` - Softfail for all other servers (mark as suspicious but don't reject)

---

### 4. DKIM Record (DomainKeys Identified Mail)
Cryptographically signs outgoing emails to verify they're from your domain.

> [!NOTE]
> This record will be generated automatically after the email server starts. You'll need to retrieve it using:
> ```bash
> docker exec mailserver cat /tmp/docker-mailserver/opendkim/keys/dewdroplabs.com/mail.txt
> ```

The output will look like:
```
mail._domainkey IN TXT ( "v=DKIM1; k=rsa; p=MIGfMA0GCS..." )
```

**Add to DNS:**
```
Type: TXT
Name: mail._domainkey
Value: v=DKIM1; k=rsa; p=MIGfMA0GCS... (copy the full key from the file)
TTL: 3600
```

---

### 5. DMARC Record (Domain-based Message Authentication)
Tells receiving servers what to do with emails that fail SPF/DKIM checks.

```
Type: TXT
Name: _dmarc
Value: v=DMARC1; p=quarantine; rua=mailto:dmarc-reports@dewdroplabs.com; pct=100; adkim=s; aspf=s
TTL: 3600
```

**What this means:**
- `p=quarantine` - Put suspicious emails in spam folder
- `rua=mailto:dmarc-reports@dewdroplabs.com` - Send daily reports to this address
- `pct=100` - Apply policy to 100% of emails
- `adkim=s` - Strict DKIM alignment
- `aspf=s` - Strict SPF alignment

---

### 6. PTR Record (Reverse DNS) ⚠️ IMPORTANT

> [!WARNING]
> **PTR records must be set through your GCP console**, not your domain registrar!

PTR records map your IP address back to your domain name. Most mail servers will reject emails if this doesn't match.

**In GCP Console:**
1. Go to **VPC Network** → **IP Addresses**
2. Find your static external IP
3. Click **Edit**
4. Set **PTR Domain Name** to: `mail.dewdroplabs.com`
5. Save

---

## DNS Verification

After setting up DNS records, verify them using these tools:

### Check all records:
```bash
# MX Record
dig MX dewdroplabs.com +short

# A Record
dig A mail.dewdroplabs.com +short

# SPF Record
dig TXT dewdroplabs.com +short

# DKIM Record (after server is running)
dig TXT mail._domainkey.dewdroplabs.com +short

# DMARC Record
dig TXT _dmarc.dewdroplabs.com +short
```

### Online Tools:
- **MX Toolbox**: https://mxtoolbox.com/SuperTool.aspx
- **DMARC Analyzer**: https://www.dmarcanalyzer.com/
- **Mail Tester**: https://www.mail-tester.com/ (send test email)

---

## Quick Reference Summary

| Record Type | Name | Value | Priority |
|-------------|------|-------|----------|
| A | mail | YOUR_GCP_PUBLIC_IP | - |
| MX | @ | mail.dewdroplabs.com | 10 |
| TXT (SPF) | @ | v=spf1 mx ~all | - |
| TXT (DKIM) | mail._domainkey | (generated after setup) | - |
| TXT (DMARC) | _dmarc | v=DMARC1; p=quarantine; rua=mailto:dmarc-reports@dewdroplabs.com | - |
| PTR | - | mail.dewdroplabs.com | - |

---

## Troubleshooting

### DNS propagation taking too long?
DNS changes can take up to 48 hours to propagate globally, but usually complete within 1-4 hours.

### Check propagation status:
```bash
# Check from different DNS servers
dig @8.8.8.8 mail.dewdroplabs.com     # Google DNS
dig @1.1.1.1 mail.dewdroplabs.com     # Cloudflare DNS
dig @208.67.222.222 mail.dewdroplabs.com  # OpenDNS
```

### Still having issues?
- Ensure TTL is set to 3600 or lower
- Clear your local DNS cache: `sudo dscacheutil -flushcache; sudo killall -HUP mDNSResponder` (macOS)
- Use https://dnschecker.org to see global propagation status
