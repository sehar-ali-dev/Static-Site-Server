#!/bin/bash

################################################################################
# Static Site Server Deployment Script
# This script uses rsync to deploy the static site to a remote server
################################################################################

# =============================================================================
# CONFIGURATION - Update these values with your server details
# =============================================================================

# Remote server IP address or domain name
SERVER_IP="YOUR_SERVER_IP"

# SSH username (usually 'root' for new servers)
SERVER_USER="root"

# Path to your SSH private key
SSH_KEY_PATH="$HOME/.ssh/static_site_deploy_key"

# Remote directory where the site will be deployed
REMOTE_DIR="/var/www/html"

# Local directory containing the static site files
LOCAL_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# =============================================================================
# DEPLOYMENT SETTINGS
# =============================================================================

# Files and directories to exclude from deployment
EXCLUDE_PATTERNS="--exclude='.git' --exclude='.DS_Store' --exclude='deploy.sh' --exclude='README.md' --exclude='nginx.conf' --exclude='.gitignore'"

# rsync options
RSYNC_OPTIONS="-avz --delete $EXCLUDE_PATTERNS -e"

# =============================================================================
# COLOR OUTPUT
# =============================================================================

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# =============================================================================
# FUNCTIONS
# =============================================================================

print_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# =============================================================================
# VALIDATION
# =============================================================================

# Check if required configuration is set
if [ "$SERVER_IP" = "YOUR_SERVER_IP" ]; then
    print_error "Please update the SERVER_IP variable in this script with your actual server IP"
    exit 1
fi

# Check if SSH key exists
if [ ! -f "$SSH_KEY_PATH" ]; then
    print_error "SSH key not found at: $SSH_KEY_PATH"
    print_info "Please generate an SSH key using: ssh-keygen -t ed25519 -f $SSH_KEY_PATH -C 'static-site-deploy'"
    print_info "Then add the public key to your server's authorized_keys"
    exit 1
fi

# Check if local directory exists
if [ ! -d "$LOCAL_DIR" ]; then
    print_error "Local directory not found: $LOCAL_DIR"
    exit 1
fi

# =============================================================================
# DEPLOYMENT
# =============================================================================

print_info "Starting deployment to $SERVER_USER@$SERVER_IP..."
print_info "Local directory: $LOCAL_DIR"
print_info "Remote directory: $REMOTE_DIR"
echo ""

# Test SSH connection first
print_info "Testing SSH connection..."
ssh -i "$SSH_KEY_PATH" -o ConnectTimeout=10 -o StrictHostKeyChecking=no "$SERVER_USER@$SERVER_IP" "echo 'SSH connection successful'" > /dev/null 2>&1

if [ $? -ne 0 ]; then
    print_error "SSH connection failed. Please check:"
    print_error "  1. Server IP is correct: $SERVER_IP"
    print_error "  2. SSH key path is correct: $SSH_KEY_PATH"
    print_error "  3. Public key is added to server's authorized_keys"
    print_error "  4. Server is accessible and SSH service is running"
    exit 1
fi

print_success "SSH connection successful"
echo ""

# Deploy using rsync
print_info "Syncing files to remote server..."
rsync $RSYNC_OPTIONS "ssh -i $SSH_KEY_PATH -o StrictHostKeyChecking=no" "$LOCAL_DIR/" "$SERVER_USER@$SERVER_IP:$REMOTE_DIR/"

if [ $? -eq 0 ]; then
    print_success "Deployment completed successfully!"
    echo ""
    print_info "Your site is now live at: http://$SERVER_IP"
    print_info "To view your site, open the URL in your browser."
else
    print_error "Deployment failed. Please check the error messages above."
    exit 1
fi

# =============================================================================
# POST-DEPLOYMENT
# =============================================================================

print_info "Checking file permissions on remote server..."
ssh -i "$SSH_KEY_PATH" "$SERVER_USER@$SERVER_IP" "chmod -R 755 $REMOTE_DIR && chown -R www-data:www-data $REMOTE_DIR 2>/dev/null || chmod -R 755 $REMOTE_DIR"

print_success "Deployment complete!"
