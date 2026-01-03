#!/bin/bash

# Script to delete an email user
# Usage: ./delete-user.sh <email>

if [ "$#" -ne 1 ]; then
    echo "Usage: $0 <email>"
    echo "Example: $0 john@dewdroplabs.com"
    exit 1
fi

EMAIL=$1

# Confirm deletion
read -p "Are you sure you want to delete $EMAIL? (y/n) " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "Cancelled."
    exit 0
fi

# Delete user from mailserver
docker exec -it mailserver setup email del "$EMAIL"

if [ $? -eq 0 ]; then
    echo "✅ Successfully deleted user: $EMAIL"
else
    echo "❌ Failed to delete user: $EMAIL"
    exit 1
fi
