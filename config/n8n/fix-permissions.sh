#!/bin/sh
set -e

# Create .n8n directory if it doesn't exist
mkdir -p /home/node/.n8n

# Adjust directory permissions
chown -R node:node /home/node/.n8n
chmod 700 /home/node/.n8n

# If config file exists, adjust its permissions
if [ -f /home/node/.n8n/config ]; then
  chmod 600 /home/node/.n8n/config
fi
