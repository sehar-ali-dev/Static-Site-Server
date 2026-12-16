# Static Site Server Project

Complete guide for setting up a static web server using Nginx and deploying with rsync. This project demonstrates how to serve a static website on a remote Linux server with automated deployment.
**📦 GitHub Repository:** [github.com/sehar-ali-dev/Static-Site-Server](https://github.com/sehar-ali-dev/Static-Site-Server)

**📚 Project URL:** [roadmap.sh/projects/static-site-server](https://roadmap.sh/projects/static-site-server)

---

## 📋 Table of Contents

1. [Project Overview](#project-overview)
2. [Prerequisites](#prerequisites)
3. [Step-by-Step Guide](#step-by-step-guide)
4. [Security Considerations](#security-considerations)
5. [Troubleshooting](#troubleshooting)
6. [Project Structure](#project-structure)

---

## 🎯 Project Overview

This project teaches you how to:

1. **Set up a remote Linux server** - Create and configure a VPS (Virtual Private Server)
2. **Connect via SSH** - Securely connect to your server using SSH keys
3. **Install and configure Nginx** - Set up a high-performance web server
4. **Create a static website** - Build a simple HTML/CSS website
5. **Deploy with rsync** - Use rsync to sync files from local to remote server
6. **Automate deployment** - Create a deploy.sh script for one-command deployment

### What is a Static Site?

A static site is a website that serves the same content to all visitors. Unlike dynamic sites (WordPress, Django, etc.) that generate content on-the-fly using server-side code and databases, static sites consist of pre-built HTML, CSS, JavaScript, and media files that are served exactly as stored.

**Advantages of Static Sites:**
- ⚡ **Fast loading** - No database queries or server-side processing
- 🔒 **Secure** - No database to hack, no server-side vulnerabilities
- 💰 **Cheap hosting** - Can be hosted on very basic servers
- 🌐 **Scalable** - Easy to distribute via CDNs (Content Delivery Networks)

---

## 📦 Prerequisites

Before starting, you need:

1. **A remote Linux server** - DigitalOcean, AWS EC2, Linode, or any VPS provider
2. **Local machine with:**
   - SSH client (pre-installed on Linux/Mac, use Git Bash or WSL on Windows)
   - rsync (pre-installed on Linux/Mac, comes with Git Bash on Windows)
3. **Basic command line knowledge**

---

## 🚀 Step-by-Step Guide

### Step 1: Set Up a Remote Linux Server

#### Option A: DigitalOcean (Recommended for beginners)

1. **Sign up at** [digitalocean.com](https://www.digitalocean.com)
2. **Create a Droplet (VPS):**
   - Click "Create" → "Droplets"
   - Choose image: **Ubuntu 22.04 LTS** or **24.04 LTS**
   - Choose plan: **Basic** ($4-6/month is sufficient)
   - Choose region: Pick one closest to you
   - Authentication: **Password** (we'll add SSH keys later)
   - Hostname: e.g., `static-site-server`
   - Click "Create Droplet"
3. **Note down:**
   - Server IP address (e.g., `143.198.123.45`)
   - Root password (emailed to you)

#### Option B: AWS EC2

1. **Sign up at** [aws.amazon.com](https://aws.amazon.com)
2. **Launch an EC2 instance:**
   - Go to EC2 Dashboard → "Launch Instance"
   - Choose AMI: **Ubuntu Server 22.04 LTS**
   - Instance type: **t2.micro** (free tier eligible)
   - Create or use existing key pair
   - Configure security group: Allow SSH (port 22) and HTTP (port 80)
   - Launch and note the instance public IP

---

### Step 2: Generate SSH Key Pair

SSH keys provide secure, passwordless authentication to your server.

#### Generate a New SSH Key:

```bash
# Generate ED25519 key (modern and secure)
ssh-keygen -t ed25519 -f ~/.ssh/static_site_deploy_key -C "static-site-deploy"
```

**What this command does:**
- `-t ed25519`: Uses ED25519 algorithm (modern, secure, fast)
- `-f ~/.ssh/static_site_deploy_key`: Specifies where to save the key
- `-C "static-site-deploy"`: Adds a comment/label to identify the key

**When prompted:**
- Enter passphrase: Press Enter (no passphrase) OR type a secure passphrase
- Confirm passphrase: Press Enter again (or repeat passphrase)

**Files created:**
```
~/.ssh/static_site_deploy_key        # PRIVATE KEY - NEVER SHARE
~/.ssh/static_site_deploy_key.pub    # PUBLIC KEY - SAFE TO SHARE
```

#### View Your Public Key:

```bash
cat ~/.ssh/static_site_deploy_key.pub
```

**Output example:**
```
ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAAILSFJ2jNMYgAgDvcP5MbC+gaioavdS/+uB/mF+k8Q1LS static-site-deploy
```

---

### Step 3: Add SSH Key to Remote Server

#### Method 1: Using ssh-copy-id (Easiest)

```bash
ssh-copy-id -i ~/.ssh/static_site_deploy_key.pub root@YOUR_SERVER_IP
```

You'll be prompted for the server password (from your VPS provider).

#### Method 2: Manual Addition

If ssh-copy-id doesn't work:

```bash
# Connect to server with password
ssh root@YOUR_SERVER_IP

# On the server, add your public key
echo "YOUR_PUBLIC_KEY_CONTENT" >> ~/.ssh/authorized_keys

# Set correct permissions
chmod 700 ~/.ssh
chmod 600 ~/.ssh/authorized_keys

# Exit server
exit
```

#### Test SSH Connection:

```bash
ssh -i ~/.ssh/static_site_deploy_key root@YOUR_SERVER_IP
```

If successful, you should see:
```
Welcome to Ubuntu 22.04.3 LTS (GNU/Linux 5.15.0-91-generic x86_64)

root@static-site-server:~#
```

---

### Step 4: Install and Configure Nginx

Nginx is a high-performance web server that will serve your static site.

#### Connect to Your Server:

```bash
ssh -i ~/.ssh/static_site_deploy_key root@YOUR_SERVER_IP
```

#### Update Package List:

```bash
sudo apt update
```

#### Install Nginx:

```bash
sudo apt install nginx -y
```

#### Check Nginx Status:

```bash
sudo systemctl status nginx
```

You should see: `Active: active (running)`

#### Test Nginx:

Open your browser and visit: `http://YOUR_SERVER_IP`

You should see the default Nginx welcome page.

---

### Step 5: Configure Nginx for Your Static Site

#### Backup Default Configuration:

```bash
sudo cp /etc/nginx/sites-available/default /etc/nginx/sites-available/default.backup
```

#### Upload Your Nginx Configuration:

**Option A: Copy the provided nginx.conf:**

On your local machine, upload the config:
```bash
scp -i ~/.ssh/static_site_deploy_key nginx.conf root@YOUR_SERVER_IP:/tmp/
```

On the server:
```bash
sudo mv /tmp/nginx.conf /etc/nginx/sites-available/default
```

**Option B: Edit directly on server:**

```bash
sudo nano /etc/nginx/sites-available/default
```

Replace the content with the `nginx.conf` file from this project, then:
- Save: `Ctrl+O`, then `Enter`
- Exit: `Ctrl+X`

#### Update server_name in config:

Edit the config and replace `your-domain.com` with:
- Your actual domain (if you have one), OR
- Your server IP address (for testing)

Example:
```nginx
server_name 143.198.123.45;
```

#### Test Nginx Configuration:

```bash
sudo nginx -t
```

You should see: `syntax is ok` and `test is successful`

#### Restart Nginx:

```bash
sudo systemctl restart nginx
```

---

### Step 6: Prepare Static Site Files

This project includes a complete static site with:

- `index.html` - Main HTML file
- `styles.css` - Styling
- `deploy.sh` - Deployment script
- `nginx.conf` - Nginx configuration

#### Copy Files to Server (Manual Method):

```bash
# From your local machine
scp -i ~/.ssh/static_site_deploy_key -r index.html styles.css root@YOUR_SERVER_IP:/var/www/html/
```

#### Set Permissions on Server:

```bash
ssh -i ~/.ssh/static_site_deploy_key root@YOUR_SERVER_IP
sudo chown -R www-data:www-data /var/www/html
sudo chmod -R 755 /var/www/html
exit
```

#### Test Your Site:

Visit: `http://YOUR_SERVER_IP`

You should see your static site!

---

### Step 7: Set Up Automated Deployment with rsync

rsync is a powerful tool for syncing files between local and remote servers. It only transfers changed files, making deployments fast.

#### Configure deploy.sh Script:

1. Open `deploy.sh` in your editor
2. Update the configuration section:

```bash
# Update these values
SERVER_IP="YOUR_SERVER_IP"          # e.g., "143.198.123.45"
SERVER_USER="root"                  # Usually "root"
SSH_KEY_PATH="$HOME/.ssh/static_site_deploy_key"
REMOTE_DIR="/var/www/html"
```

3. Save the file

#### Make deploy.sh Executable:

```bash
chmod +x deploy.sh
```

#### Deploy Your Site:

```bash
./deploy.sh
```

The script will:
1. Test SSH connection
2. Sync files using rsync
3. Set correct permissions
4. Report success or errors

#### What rsync Does:

- Only transfers changed files (fast!)
- Preserves file permissions
- Can delete files on remote that don't exist locally (with `--delete`)
- Compresses data during transfer
- Resumes interrupted transfers

---

### Step 8: (Optional) Point a Domain to Your Server

#### Buy a Domain:

Purchase from Namecheap, GoDaddy, Google Domains, etc.

#### Configure DNS:

1. Go to your domain registrar's DNS settings
2. Add an A record:
   - Type: A
   - Name: @ (or www)
   - Value: YOUR_SERVER_IP
   - TTL: 3600 (or default)

#### Update Nginx Config:

Edit `/etc/nginx/sites-available/default`:
```nginx
server_name your-domain.com www.your-domain.com;
```

Restart Nginx:
```bash
sudo systemctl restart nginx
```

#### Visit Your Domain:

Open: `http://your-domain.com`

---

## 🔒 Security Considerations

### 1. SSH Key Security

**✅ DO:**
- Use strong passphrases for SSH keys (optional but recommended)
- Keep private keys on your local machine only
- Set correct permissions: `chmod 600 ~/.ssh/static_site_deploy_key`
- Use ED25519 or RSA 4096-bit keys

**❌ NEVER:**
- Commit private keys to Git (they're in .gitignore)
- Share private keys via email, chat, or unencrypted channels
- Use the same key for multiple servers (create separate keys)
- Leave keys with default names if possible

### 2. Server Security

**Essential Security Measures:**

```bash
# Update system regularly
sudo apt update && sudo apt upgrade -y

# Install firewall
sudo apt install ufw -y
sudo ufw allow ssh
sudo ufw allow http
sudo ufw allow https
sudo ufw enable

# Disable password authentication (after SSH keys work)
sudo nano /etc/ssh/sshd_config
# Set: PasswordAuthentication no
sudo systemctl restart ssh

# Install fail2ban (protects against brute-force)
sudo apt install fail2ban -y
sudo systemctl start fail2ban
sudo systemctl enable fail2ban
```

### 3. Nginx Security

The provided `nginx.conf` includes:
- Security headers (X-Frame-Options, X-Content-Type-Options, etc.)
- Gzip compression for faster loading
- Proper MIME types
- Access to hidden files denied

### 4. File Permissions

```bash
# Web files should be owned by www-data
sudo chown -R www-data:www-data /var/www/html

# Directories: 755 (rwxr-xr-x)
# Files: 644 (rw-r--r--)
sudo find /var/www/html -type d -exec chmod 755 {} \;
sudo find /var/www/html -type f -exec chmod 644 {} \;
```

### 5. HTTPS (SSL/TLS)

For production, always use HTTPS:

```bash
# Install Certbot for Let's Encrypt free SSL
sudo apt install certbot python3-certbot-nginx -y

# Obtain and configure SSL certificate
sudo certbot --nginx -d your-domain.com -d www.your-domain.com

# Auto-renewal is configured automatically
```

---

## 🔧 Troubleshooting

### SSH Connection Issues

**Problem:** `Permission denied (publickey)`

**Solutions:**
1. Verify public key is in server's `~/.ssh/authorized_keys`
2. Check private key path is correct
3. Ensure permissions: `chmod 600 ~/.ssh/static_site_deploy_key`
4. Try with verbose output: `ssh -v -i ~/.ssh/static_site_deploy_key root@SERVER_IP`

### Nginx Issues

**Problem:** 403 Forbidden or 404 Not Found

**Solutions:**
1. Check file permissions: `ls -la /var/www/html`
2. Ensure files are owned by www-data
3. Check Nginx error log: `sudo tail -f /var/log/nginx/error.log`
4. Test config: `sudo nginx -t`

### rsync Issues

**Problem:** rsync connection failed

**Solutions:**
1. Test SSH connection first
2. Check remote directory exists: `ssh server "ls -la /var/www/html"`
3. Ensure rsync is installed on both machines
4. Check firewall rules

### Permission Denied

**Problem:** Can't write to /var/www/html

**Solutions:**
```bash
# Fix ownership
sudo chown -R www-data:www-data /var/www/html

# Fix permissions
sudo chmod -R 755 /var/www/html
```

---

## 📁 Project Structure

```
static-site-server/
├── index.html          # Main HTML file
├── styles.css          # CSS styling
├── deploy.sh           # Deployment script (rsync)
├── nginx.conf          # Nginx configuration
├── .gitignore          # Git ignore rules (excludes private keys)
└── README.md           # This file
```

---

## 📝 Summary of Commands

### Local Machine:

```bash
# Generate SSH key
ssh-keygen -t ed25519 -f ~/.ssh/static_site_deploy_key -C "static-site-deploy"

# Copy key to server
ssh-copy-id -i ~/.ssh/static_site_deploy_key.pub root@YOUR_SERVER_IP

# Test SSH connection
ssh -i ~/.ssh/static_site_deploy_key root@YOUR_SERVER_IP

# Deploy site
./deploy.sh
```

### Remote Server:

```bash
# Update system
sudo apt update && sudo apt upgrade -y

# Install Nginx
sudo apt install nginx -y

# Check Nginx status
sudo systemctl status nginx

# Test Nginx config
sudo nginx -t

# Restart Nginx
sudo systemctl restart nginx

# Set file permissions
sudo chown -R www-data:www-data /var/www/html
sudo chmod -R 755 /var/www/html

# Install firewall
sudo apt install ufw -y
sudo ufw allow ssh
sudo ufw allow http
sudo ufw enable

# Install fail2ban
sudo apt install fail2ban -y
sudo systemctl start fail2ban
sudo systemctl enable fail2ban
```

---

## ✅ Project Completion Checklist

- [x] Set up remote Linux server (DigitalOcean/AWS)
- [x] Generate SSH key pair for authentication
- [x] Add SSH public key to server
- [x] Connect to server via SSH successfully
- [x] Install Nginx web server
- [x] Configure Nginx for static site
- [x] Create static website (HTML/CSS)
- [x] Deploy files to server manually
- [x] Create deploy.sh script with rsync
- [x] Test automated deployment
- [x] Configure security measures (firewall, fail2ban)
- [x] Document everything in README.md
- [x] Explain security considerations

---

## 🎓 Learning Outcomes

After completing this project, you will understand:

1. **How VPS hosting works** - Remote server basics
2. **SSH authentication** - Key-based vs password authentication
3. **Web server configuration** - Nginx basics
4. **File synchronization** - How rsync works
5. **Automation** - Shell scripting for deployment
6. **Security best practices** - SSH keys, firewalls, permissions

---

## 🌐 Additional Resources

- [DigitalOcean Tutorials](https://www.digitalocean.com/community/tutorials)
- [Nginx Documentation](https://nginx.org/en/docs/)
- [rsync Manual](https://linux.die.net/man/1/rsync)
- [SSH Key Generation Guide](https://www.ssh.com/academy/ssh/key)
- [Let's Encrypt SSL](https://letsencrypt.org/)

---

## 📄 License

This project is open source and available for educational purposes.

---

## 🚀 Git Setup and GitHub Push

To push this project to GitHub, follow these steps:

### 1. Initialize Git Repository:

```bash
cd /home/seharali/deployment\ workflow/static-site-server
git init
```

### 2. Add All Files:

```bash
git add .
```

### 3. Create Initial Commit:

```bash
git commit -m "Initial commit: Static Site Server project with Nginx and rsync deployment"
```

### 4. Create GitHub Repository:

1. Go to [github.com](https://github.com) and sign in
2. Click the "+" icon → "New repository"
3. Repository name: `static-site-server`
4. Description: "Static site deployment with Nginx and rsync"
5. Make it **Public** or **Private** (your choice)
6. Click "Create repository"

### 5. Link Local Repository to GitHub:

```bash
git remote add origin https://github.com/YOUR_USERNAME/static-site-server.git
```

Replace `YOUR_USERNAME` with your actual GitHub username.

### 6. Push to GitHub:

```bash
git branch -M main
git push -u origin main
```

You'll be prompted for your GitHub username and password (or personal access token).

### 7. Verify:

Visit `https://github.com/sehar-ali-dev/Static-Site-Server` to see your repository.

---

**Project Completed:** December 2026
**Author:** Sehar Ali
