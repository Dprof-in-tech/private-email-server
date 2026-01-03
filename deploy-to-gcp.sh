#!/bin/bash

# Quick Deployment Guide for Email Server
# Run these commands from your LOCAL machine

echo "📦 Email Server Deployment for dewdroplabs.com"
echo "================================================"
echo ""

# Step 1: Get your GCP VM details
echo "Step 1: What's your GCP VM name and zone?"
echo "Example: mail-server, us-central1-a"
read -p "VM Name: " VM_NAME
read -p "Zone: " ZONE

echo ""
echo "Step 2: Getting VM's public IP..."
PUBLIC_IP=$(gcloud compute instances describe $VM_NAME --zone=$ZONE --format='get(networkInterfaces[0].accessConfigs[0].natIP)')
echo "✅ Public IP: $PUBLIC_IP"

echo ""
echo "Step 3: Uploading email server files to VM..."
gcloud compute scp --recurse \
  /Users/prof/.gemini/antigravity/scratch/private-email-server \
  $VM_NAME:~/ \
  --zone=$ZONE

if [ $? -eq 0 ]; then
    echo "✅ Files uploaded successfully!"
else
    echo "❌ Upload failed. Check your VM name and zone."
    exit 1
fi

echo ""
echo "Step 4: SSH into VM and run installation..."
echo "Run these commands on the VM:"
echo ""
echo "cd ~/private-email-server"
echo "./setup.sh"
echo ""
echo "Opening SSH session now..."
gcloud compute ssh $VM_NAME --zone=$ZONE
