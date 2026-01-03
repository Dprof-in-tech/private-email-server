#!/bin/bash

# Script to add a new email user
# Usage: ./add-user.sh <email> <password>

if [ "$#" -ne 2 ]; then
    echo "Usage: $0 <email> <password>"
    echo "Example: $0 john@dewdroplabs.com mySecurePassword123"
    exit 1
fi

EMAIL=$1
PASSWORD=$2

# Add user to mailserver
docker exec -it mailserver setup email add "$EMAIL" "$PASSWORD"

if [ $? -eq 0 ]; then
    echo "✅ Successfully added user: $EMAIL"
else
    echo "❌ Failed to add user: $EMAIL"
    exit 1
fi
