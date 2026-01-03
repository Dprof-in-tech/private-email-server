#!/bin/bash

# Quick Setup Script for Email Server
# Run this on your GCP VM after uploading the files

set -e  # Exit on error

echo "🚀 Starting email server setup..."

# Check if Docker is installed
if ! command -v docker &> /dev/null; then
    echo "📦 Installing Docker..."
    curl -fsSL https://get.docker.com | sh
    sudo usermod -aG docker $USER
    echo "✅ Docker installed. Please log out and back in, then run this script again."
    exit 0
fi

# Check if Docker Compose is installed
if ! command -v docker-compose &> /dev/null; then
    echo "📦 Installing Docker Compose..."
    sudo apt update
    sudo apt install docker-compose -y
fi

# Get public IP
PUBLIC_IP=$(curl -s ifconfig.me)
echo "📍 Your public IP: $PUBLIC_IP"

# Verify .env file exists
if [ ! -f .env ]; then
    echo "❌ Error: .env file not found!"
    echo "Please create .env file with your domain configuration."
    exit 1
fi

echo ""
echo "⚠️  IMPORTANT CHECKS:"
echo "1. Have you configured DNS A record for mail.dewdroplabs.com pointing to $PUBLIC_IP?"
read -p "   (y/n) " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "Please configure DNS first. See DNS-SETUP.md"
    exit 1
fi

echo "2. Have you configured MX record for dewdroplabs.com?"
read -p "   (y/n) " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "Please configure DNS first. See DNS-SETUP.md"
    exit 1
fi

echo "3. Have you set PTR record in GCP console?"
read -p "   (y/n) " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "Please set PTR record in GCP. See GCP-DEPLOYMENT.md"
    exit 1
fi

echo ""
echo "🚀 Starting email server..."
docker-compose up -d

echo ""
echo "⏳ Waiting for services to initialize (this takes 2-3 minutes)..."
sleep 30

echo ""
echo "📊 Checking service status..."
docker-compose ps

echo ""
echo "✅ Email server is starting!"
echo ""
echo "Next steps:"
echo "1. Wait 2-3 minutes for full initialization"
echo "2. Get DKIM key: docker exec mailserver cat /tmp/docker-mailserver/opendkim/keys/dewdroplabs.com/mail.txt"
echo "3. Add DKIM key to DNS (see DNS-SETUP.md)"
echo "4. Create first user: ./scripts/add-user.sh admin@dewdroplabs.com YourPassword"
echo "5. Access webmail: http://$PUBLIC_IP:8080"
echo ""
echo "📖 For detailed instructions, see README.md"
