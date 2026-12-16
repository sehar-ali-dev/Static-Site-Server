#!/usr/bin/env bash
set -euo pipefail

LOCAL_DIR="$HOME/static-site-server/"
REMOTE_HOST="wsl-server-1"
REMOTE_DIR="/var/www/static-site/"

echo "Deploying static site via rsync over SSH..."
rsync -avz --delete \
  --exclude='.git/' \
  --exclude='.gitignore' \
  --exclude='README.md' \
  --exclude='deploy.sh' \
  --exclude='nginx.conf' \
  --exclude='*.key' \
  --exclude='*.pem' \
  -e "ssh -i $HOME/.ssh/static_site_deploy_key" \
  "$LOCAL_DIR" "${REMOTE_HOST}:${REMOTE_DIR}"
echo "Deployment complete!"
