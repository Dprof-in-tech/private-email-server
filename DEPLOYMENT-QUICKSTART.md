# Quick Deployment Checklist

## Before You Start

**CRITICAL:** Configure DNS first, or SSL certificates will fail!

### DNS Records to Set Up Now

Go to your domain registrar (where you bought dewdroplabs.com) and add these records:

1. **A Record**
   - Name: `mail`
   - Value: `<YOUR_VM_PUBLIC_IP>`
   - TTL: 3600

2. **MX Record**
   - Name: `@`
   - Value: `mail.dewdroplabs.com`
   - Priority: 10

3. **SPF Record (TXT)**
   - Name: `@`
   - Value: `v=spf1 mx ~all`

4. **DMARC Record (TXT)**
   - Name: `_dmarc`
   - Value: `v=DMARC1; p=quarantine; rua=mailto:dmarc-reports@dewdroplabs.com`

**Wait 15-30 minutes for DNS to propagate before proceeding!**

---

## Deployment Steps

### Option 1: Automated (Easiest)

From your local machine, run:

```bash
cd /Users/prof/.gemini/antigravity/scratch/private-email-server
./deploy-to-gcp.sh
```

This will:
- Upload all files to your VM
- SSH into the VM automatically
- Ask for your VM name and zone

---

### Option 2: Manual Steps

If you prefer manual control:

#### 1. Get Your VM's Public IP

```bash
gcloud compute instances describe YOUR_VM_NAME \
  --zone=YOUR_ZONE \
  --format='get(networkInterfaces[0].accessConfigs[0].natIP)'
```

#### 2. Upload Files to VM

```bash
gcloud compute scp --recurse \
  /Users/prof/.gemini/antigravity/scratch/private-email-server \
  YOUR_VM_NAME:~/ \
  --zone=YOUR_ZONE
```

#### 3. SSH into VM

```bash
gcloud compute ssh YOUR_VM_NAME --zone=YOUR_ZONE
```

#### 4. On the VM, Install Docker

```bash
# Update packages
sudo apt update && sudo apt upgrade -y

# Install Docker
curl -fsSL https://get.docker.com | sh
sudo usermod -aG docker $USER

# Install Docker Compose
sudo apt install docker-compose -y

# Log out and back in for group changes to take effect
exit
```

Then SSH back in:
```bash
gcloud compute ssh YOUR_VM_NAME --zone=YOUR_ZONE
```

#### 5. On the VM, Deploy Email Server

```bash
cd ~/private-email-server

# Run the setup script
./setup.sh

# Or manually start with:
# docker-compose up -d
```

#### 6. Get DKIM Key (after server starts)

Wait 2-3 minutes for initialization, then:

```bash
docker exec mailserver cat /tmp/docker-mailserver/opendkim/keys/dewdroplabs.com/mail.txt
```

Copy the output and add it as a DNS TXT record:
- Name: `mail._domainkey`
- Value: `<paste the DKIM key>`

#### 7. Create Your First Email Account

```bash
./scripts/add-user.sh admin@dewdroplabs.com YourSecurePassword123
```

#### 8. Test Webmail

Open in browser:
```
http://<YOUR_VM_PUBLIC_IP>:8080
```

Login with:
- Email: `admin@dewdroplabs.com`
- Password: `YourSecurePassword123`

---

## Troubleshooting

### Check if Docker is running
```bash
docker ps
```

### View server logs
```bash
docker-compose logs -f mailserver
```

### Check firewall rules
```bash
gcloud compute firewall-rules list | grep -E 'email|25|587|993'
```

### Verify DNS propagation
```bash
dig A mail.dewdroplabs.com +short
dig MX dewdroplabs.com +short
```

---

## Important Notes

- **DNS must be configured and propagated** before running setup (15-30 min wait)
- **PTR record** must be set in GCP Console (VPC Network → IP Addresses)
- **DKIM key** needs to be added to DNS after server starts
- **Port 8080** is for webmail (you can set up nginx/reverse proxy later for HTTPS)

---

## Next Steps After Deployment

1. Send test email to Gmail/personal email
2. Check deliverability score: https://www.mail-tester.com/
3. Set up regular backups
4. Consider setting up reverse proxy for HTTPS webmail access

---

Need help? Check:
- [README.md](file:///Users/prof/.gemini/antigravity/scratch/private-email-server/README.md) - Full documentation
- [DNS-SETUP.md](file:///Users/prof/.gemini/antigravity/scratch/private-email-server/DNS-SETUP.md) - DNS details
- [GCP-DEPLOYMENT.md](file:///Users/prof/.gemini/antigravity/scratch/private-email-server/GCP-DEPLOYMENT.md) - GCP-specific setup
