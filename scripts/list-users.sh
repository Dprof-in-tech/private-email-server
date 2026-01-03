#!/bin/bash

# Script to list all email users
# Usage: ./list-users.sh

echo "📧 Email accounts on this server:"
echo "=================================="
docker exec -it mailserver setup email list
