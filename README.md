# Private Email Server for dewdroplabs.com (ARCHIVED)

> [!WARNING]
> **PROJECT STATUS: ARCHIVED**
> This project has been archived as of Jan 2026. While the receive path and webmail interface are fully functional, **outbound email on Google Cloud Platform (GCP) is blocked by default** (Port 25 is restricted).
>
> **Known Status:**
> - ✅ Receiving Emails (IMAP/Port 25 Incoming) - **WORKING**
> - ✅ Webmail (Roundcube) - **WORKING**
> - ✅ SSL/TLS (Let's Encrypt) - **WORKING (Manual Configuration)**
> - ❌ Sending Emails (SMTP/Port 25 Outbound) - **BLOCKED by GCP**

A complete, production-ready email server solution running on Google Cloud Platform (GCP).

## 🎯 What You Get

- **SMTP Server** (send emails)
- **IMAP Server** (receive emails)
- **Webmail Interface** (Roundcube)
- **Spam Filtering** (SpamAssassin)
- **Email Authentication** (SPF, DKIM, DMARC)
- **Security** (Fail2ban, SSL/TLS)
- **User Management Scripts**

## 📋 Prerequisites

1. **Domain Name**: dewdroplabs.com ✅
2. **GCP e2-micro VM Instance** with:
   - Ubuntu 20.04 or later
   - Static external IP address
   - At least 1GB RAM
3. **Docker & Docker Compose** installed on the VM
4. **Access to DNS settings** for dewdroplabs.com

---

## 🚀 Quick Start Guide

### Step 1: Set Up GCP VM

1. **Create a static external IP** in GCP Console:
   - VPC Network → External IP addresses → Reserve Static Address
   - Name it `mail-server-ip`

2. **Create firewall rules** to allow email traffic:
   ```bash
   # In GCP Console: VPC Network → Firewall rules → Create Firewall Rule
   # Or use gcloud CLI:
   gcloud compute firewall-rules create allow-email \
     --allow tcp:25,tcp:587,tcp:465,tcp:143,tcp:993,tcp:8080 \
     --source-ranges 0.0.0.0/0 \
     --description "Allow email server ports"
   ```

3. **SSH into your VM**:
   ```bash
   gcloud compute ssh YOUR_VM_NAME
   ```

---

### Step 2: Install Docker

On your GCP VM, run:

```bash
# Update packages
sudo apt update && sudo apt upgrade -y

# Install Docker
curl -fsSL https://get.docker.com -o get-docker.sh
sudo sh get-docker.sh

# Install Docker Compose
sudo apt install docker-compose -y

# Add your user to docker group
sudo usermod -aG docker $USER

# Log out and back in for group changes to take effect
exit
# Then SSH back in
```

---

### Step 3: Configure DNS

> [!IMPORTANT]
> **Do this BEFORE starting the server!** SSL certificates require DNS to be configured.

See [DNS-SETUP.md](file:///Users/prof/.gemini/antigravity/scratch/private-email-server/DNS-SETUP.md) for detailed instructions.

**Quick checklist:**
- [ ] A record: `mail.dewdroplabs.com` → Your GCP IP
- [ ] MX record: `@` → `mail.dewdroplabs.com`
- [ ] SPF record: `v=spf1 mx ~all`
- [ ] PTR record in GCP: Set to `mail.dewdroplabs.com`
- [ ] Wait 15-30 minutes for DNS propagation

**Verify DNS:**
```bash
dig A mail.dewdroplabs.com +short
dig MX dewdroplabs.com +short
```

---

### Step 4: Deploy Email Server

On your GCP VM:

```bash
# Upload this entire directory to your VM
# Option 1: Using SCP from your local machine
scp -r private-email-server YOUR_VM_NAME:~/

# Option 2: Clone from git (if you've pushed to a repo)
git clone YOUR_REPO_URL
cd private-email-server
```

**Start the server:**

```bash
cd ~/private-email-server

# Start services
docker-compose up -d

# Check status
docker-compose ps

# View logs
docker-compose logs -f mailserver
```

**Wait for initialization** (this takes 3-5 minutes):
- SSL certificates will be generated automatically
- DKIM keys will be created
- Services will start

---

### Step 5: Get DKIM Key and Update DNS

After the server starts, retrieve your DKIM public key:

```bash
docker exec mailserver cat /tmp/docker-mailserver/opendkim/keys/dewdroplabs.com/mail.txt
```

Add this as a TXT record in your DNS (see [DNS-SETUP.md](file:///Users/prof/.gemini/antigravity/scratch/private-email-server/DNS-SETUP.md) for details).

---

### Step 6: Create Your First Email Account

```bash
# Using the helper script
./scripts/add-user.sh admin@dewdroplabs.com SecurePassword123!

# Or manually
docker exec -it mailserver setup email add admin@dewdroplabs.com SecurePassword123!
```

---

### Step 7: Test Your Email Server

#### Access Webmail:
Open your browser and navigate to:
```
http://YOUR_GCP_IP:8080
```

Login with:
- **Email**: admin@dewdroplabs.com
- **Password**: SecurePassword123!

#### Send a test email:
1. Log into webmail
2. Compose an email to your Gmail/personal email
3. Check if it arrives (check spam folder too)

#### Test receiving email:
Send an email FROM your Gmail to admin@dewdroplabs.com

---

## 👥 User Management

### Add a new user:
```bash
./scripts/add-user.sh john@dewdroplabs.com MyPassword123
```

### Delete a user:
```bash
./scripts/delete-user.sh john@dewdroplabs.com
```

### List all users:
```bash
./scripts/list-users.sh
```

### Change a user's password:
```bash
docker exec -it mailserver setup email update admin@dewdroplabs.com NewPassword456
```

---

## 🔧 Configuration

### Update email address for Let's Encrypt notifications:
Edit `.env` file:
```bash
LETSENCRYPT_EMAIL=your-email@dewdroplabs.com
```

Then restart:
```bash
docker-compose down && docker-compose up -d
```

### Adjust spam filtering:
Edit `mailserver.env`:
```bash
SPAMASSASSIN_SPAM_TO_INBOX=1  # Allow spam in inbox (with [SPAM] tag)
```

### Enable antivirus (if you upgrade to larger instance):
Edit `mailserver.env`:
```bash
ENABLE_CLAMAV=1  # Warning: Requires ~500MB extra RAM
```

---

## 📊 Monitoring & Maintenance

### View logs:
```bash
# All services
docker-compose logs -f

# Just mailserver
docker-compose logs -f mailserver

# Just webmail
docker-compose logs -f roundcube
```

### Check email queue:
```bash
docker exec mailserver postqueue -p
```

### View Fail2ban status (security):
```bash
docker exec mailserver setup fail2ban status
```

### Restart services:
```bash
docker-compose restart
```

---

## 🧪 Testing & Verification

### Test email deliverability:
1. Visit https://www.mail-tester.com/
2. Send an email from your account to the provided test address
3. Check your score (aim for 10/10)

### Test SMTP connection:
```bash
openssl s_client -connect mail.dewdroplabs.com:587 -starttls smtp
```

### Test IMAP connection:
```bash
openssl s_client -connect mail.dewdroplabs.com:993
```

### Check DNS records:
```bash
# SPF
dig TXT dewdroplabs.com +short

# DKIM
dig TXT mail._domainkey.dewdroplabs.com +short

# DMARC
dig TXT _dmarc.dewdroplabs.com +short
```

---

## 🔒 Security Best Practices

1. **Use strong passwords** for all email accounts
2. **Keep Docker images updated**:
   ```bash
   docker-compose pull
   docker-compose up -d
   ```
3. **Monitor logs regularly** for suspicious activity
4. **Backup email data** regularly:
   ```bash
   tar -czf email-backup-$(date +%Y%m%d).tar.gz docker-data/
   ```
5. **Enable firewall** on GCP (done in Step 1)

---

## 🐛 Troubleshooting

### SSL certificate not generating:
```bash
# Check DNS is pointing correctly
dig A mail.dewdroplabs.com +short

# Restart mailserver
docker-compose restart mailserver

# Check logs for certificate errors
docker-compose logs mailserver | grep -i letsencrypt
```

### Emails going to spam:
- Verify all DNS records (SPF, DKIM, DMARC)
- Check your IP reputation: https://mxtoolbox.com/blacklists.aspx
- Ensure PTR record is set in GCP
- Test deliverability: https://www.mail-tester.com/

### Cannot send emails:
```bash
# Check if SMTP ports are open
sudo netstat -tlnp | grep -E ':25|:587'

# Check GCP firewall rules
gcloud compute firewall-rules list | grep email

# Test SMTP manually
telnet mail.dewdroplabs.com 587
```

### Cannot receive emails:
```bash
# Check MX record
dig MX dewdroplabs.com +short

# Check if port 25 is open
sudo netstat -tlnp | grep :25

# Check mail queue
docker exec mailserver postqueue -p
```

### Webmail not accessible:
```bash
# Check if roundcube is running
docker ps | grep roundcube

# Check logs
docker-compose logs roundcube

# Restart webmail
docker-compose restart roundcube
```

---

## 📂 File Structure

```
private-email-server/
├── docker-compose.yml          # Main orchestration file
├── .env                        # Domain and SSL configuration
├── mailserver.env              # Mail server settings
├── scripts/
│   ├── add-user.sh            # Add email account
│   ├── delete-user.sh         # Delete email account
│   └── list-users.sh          # List all accounts
├── docker-data/                # Persistent data (auto-created)
│   ├── dms/
│   │   ├── mail-data/         # Email storage
│   │   ├── mail-state/        # Server state
│   │   ├── mail-logs/         # Logs
│   │   └── config/            # DKIM keys, etc.
│   └── roundcube/             # Webmail data
├── README.md                   # This file
└── DNS-SETUP.md               # DNS configuration guide
```

---

## 🆘 Getting Help

- **Docker Mailserver Docs**: https://docker-mailserver.github.io/docker-mailserver/latest/
- **Roundcube**: https://roundcube.net/
- **Check Server Status**: `docker-compose ps`
- **View Logs**: `docker-compose logs -f`

---

## 📝 Notes for GCP e2-micro

- **ClamAV is disabled** to save RAM (~500MB)
- If you need antivirus, upgrade to e2-small or larger
- The server uses ~600-800MB RAM without ClamAV
- Monitor memory usage: `free -h`

---

## ✅ Post-Installation Checklist

- [ ] DNS records configured and propagated
- [ ] PTR record set in GCP
- [ ] Server started successfully
- [ ] SSL certificates generated
- [ ] DKIM key added to DNS
- [ ] First email account created
- [ ] Test email sent and received
- [ ] Webmail accessible
- [ ] Mail-tester.com score 8+ / 10
- [ ] Backups configured

---

**Congratulations! 🎉 Your private email server is ready!**

For detailed DNS setup instructions, see [DNS-SETUP.md](file:///Users/prof/.gemini/antigravity/scratch/private-email-server/DNS-SETUP.md)
