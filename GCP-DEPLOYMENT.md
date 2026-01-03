# GCP Deployment Guide

Quick reference for deploying on Google Cloud Platform.

## 1. Reserve Static IP

```bash
gcloud compute addresses create mail-server-ip \
  --region=us-central1
```

Get the IP address:
```bash
gcloud compute addresses describe mail-server-ip --region=us-central1
```

## 2. Create Firewall Rules

```bash
gcloud compute firewall-rules create allow-email-server \
  --allow tcp:25,tcp:587,tcp:465,tcp:143,tcp:993,tcp:8080,tcp:443 \
  --source-ranges 0.0.0.0/0 \
  --description "Allow email server and webmail ports"
```

## 3. Create VM Instance

```bash
gcloud compute instances create mail-server \
  --zone=us-central1-a \
  --machine-type=e2-micro \
  --boot-disk-size=30GB \
  --boot-disk-type=pd-standard \
  --image-family=ubuntu-2004-lts \
  --image-project=ubuntu-os-cloud \
  --address=mail-server-ip
```

## 4. Set PTR Record

```bash
# Get your static IP
IP=$(gcloud compute addresses describe mail-server-ip --region=us-central1 --format="value(address)")

# Set PTR record (reverse DNS)
gcloud compute instances set-reverse-dns mail-server \
  --zone=us-central1-a \
  --reverse-dns=mail.dewdroplabs.com
```

Or via Console:
1. VPC Network → External IP addresses
2. Click on mail-server-ip
3. Set **PTR Domain Name** to: `mail.dewdroplabs.com`

## 5. SSH and Setup

```bash
# SSH into instance
gcloud compute ssh mail-server --zone=us-central1-a

# Install Docker
curl -fsSL https://get.docker.com | sh
sudo usermod -aG docker $USER

# Install Docker Compose
sudo apt install docker-compose -y

# Exit and reconnect for group changes
exit
gcloud compute ssh mail-server --zone=us-central1-a
```

## 6. Upload Server Files

From your local machine:

```bash
# Upload entire directory
gcloud compute scp --recurse \
  /Users/prof/.gemini/antigravity/scratch/private-email-server \
  mail-server:~/ \
  --zone=us-central1-a
```

## 7. Start Server

On the VM:

```bash
cd ~/private-email-server
docker-compose up -d
```

## 8. Monitor Resources

```bash
# Check memory usage
free -h

# Monitor in real-time
watch -n 2 free -h

# Check disk usage
df -h
```

## Cost Estimate

**GCP e2-micro** (US Central region):
- VM Instance: ~$6-7/month (with always-free tier: FREE for 1 instance)
- Static IP: ~$3/month (FREE when attached to running instance)
- Bandwidth: ~$0.12/GB egress

**Estimated total: $0-10/month** (depending on usage and free tier eligibility)

## Optimization Tips

1. **Use preemptible instance** (saves 60-91%):
   ```bash
   --preemptible
   ```
   Note: Instance will shut down after 24 hours

2. **Snapshot for backups**:
   ```bash
   gcloud compute disks snapshot mail-server \
     --snapshot-names=mail-backup-$(date +%Y%m%d) \
     --zone=us-central1-a
   ```

3. **Setup automatic snapshots** via GCP Console:
   - Compute Engine → Snapshots → Snapshot schedules
   - Create schedule for daily backups
