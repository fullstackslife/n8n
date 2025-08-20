# n8n Production Deployment Guide

This guide helps you deploy n8n with production-grade security and configuration to eliminate all those nagging warnings.

## 🚀 Quick Start

### Option 1: Automated Setup (Recommended)
```bash
# On Linux/macOS
chmod +x setup-n8n.sh
./setup-n8n.sh

# On Windows PowerShell
.\setup-n8n.ps1
```

### Option 2: Manual Setup
1. Copy `env.example` to `.env`
2. Generate encryption key: `openssl rand -hex 32`
3. Update `.env` with your key
4. Run: `docker compose up -d`

## 🔐 What This Configuration Fixes

### ✅ Encryption Key Warning
- **Problem**: "No encryption key found" - n8n generates random keys that don't persist
- **Solution**: `N8N_ENCRYPTION_KEY` environment variable with persistent key
- **Why**: Credentials and sensitive data stay decryptable across restarts

### ✅ File Permissions Warning
- **Problem**: "Permissions ... are too wide" - loose config file permissions
- **Solution**: `N8N_ENFORCE_SETTINGS_FILE_PERMISSIONS=true` + proper directory perms
- **Why**: Prevents unauthorized access to configuration files

### ✅ Task Runners Warning
- **Problem**: "Task runners will be on by default soon" - deprecation warning
- **Solution**: `N8N_RUNNERS_ENABLED=true` with `internal` mode
- **Why**: Future-proofs your setup and enables better workflow execution

### ✅ License SDK Warning
- **Problem**: "license SDK... not initialized" - renewal skipped
- **Solution**: Configure `N8N_LICENSE_ACTIVATION_KEY` if using paid features
- **Why**: Enables auto-renewal and proper license management

## 🛡️ Security Features Enabled

- **File Access Blocking**: `N8N_BLOCK_FILE_ACCESS_TO_N8N_FILES=true`
- **Environment Access Blocking**: `N8N_BLOCK_ENV_ACCESS_IN_NODE=true`
- **Settings File Permission Enforcement**: `N8N_ENFORCE_SETTINGS_FILE_PERMISSIONS=true`
- **Restrictive Directory Permissions**: 700 for data directories, 600 for config files

## 📁 Directory Structure

```
./
├── docker-compose.yml          # Main deployment configuration
├── .env                        # Environment variables (created by setup script)
├── env.example                 # Environment template
├── setup-n8n.sh               # Linux/macOS setup script
├── setup-n8n.ps1              # Windows PowerShell setup script
├── n8n_data/                  # Persistent data storage
└── n8n_logs/                  # Log files
```

## 🔧 Configuration Options

### Required Environment Variables
```bash
N8N_ENCRYPTION_KEY=your_32_character_hex_string
```

### Optional Environment Variables
```bash
# Database (defaults to SQLite)
DB_TYPE=postgresdb
DB_POSTGRESDB_HOST=localhost
DB_POSTGRESDB_PORT=5432
DB_POSTGRESDB_DATABASE=n8n
DB_POSTGRESDB_USER=n8n
DB_POSTGRESDB_PASSWORD=your_password

# User Management
N8N_MFA_ENABLED=true
N8N_USER_MANAGEMENT_DISABLED=false

# SMTP for user invites
N8N_EMAIL_MODE=smtp
N8N_SMTP_HOST=smtp.gmail.com
N8N_SMTP_PORT=587
N8N_SMTP_USER=your_email
N8N_SMTP_PASS=your_app_password

# License Management (paid features)
N8N_LICENSE_ACTIVATION_KEY=your_key
N8N_LICENSE_AUTO_RENEW_ENABLED=true

# Webhook Configuration
N8N_WEBHOOK_URL=https://your-domain.com/
```

## 🐳 Docker Commands

```bash
# Start n8n
docker compose up -d

# View logs
docker compose logs -f

# Stop n8n
docker compose down

# Restart n8n
docker compose restart

# Check status
docker compose ps

# Update to latest version
docker compose pull
docker compose up -d
```

## 🔍 Troubleshooting

### Common Issues

1. **Port already in use**
   ```bash
   # Check what's using port 5678
   netstat -tulpn | grep 5678
   # Or change port in docker-compose.yml
   ```

2. **Permission denied errors**
   ```bash
   # Fix directory permissions
   chmod 700 n8n_data n8n_logs
   chmod 600 n8n_data/config 2>/dev/null || true
   ```

3. **Database connection issues**
   - Check if SQLite file is writable
   - Verify PostgreSQL connection if using external DB

4. **Encryption key errors**
   - Ensure `.env` file exists and contains `N8N_ENCRYPTION_KEY`
   - Key must be exactly 32 characters (64 hex digits)

### Health Check
The container includes a health check that pings `http://localhost:5678/healthz`. If it fails:
```bash
# Check container logs
docker compose logs n8n

# Check container status
docker compose ps
```

## 🌐 Production Considerations

### Reverse Proxy Setup
For production deployments, put n8n behind a reverse proxy (nginx, Traefik, etc.):

```yaml
# Add to docker-compose.yml
labels:
  - "traefik.enable=true"
  - "traefik.http.routers.n8n.rule=Host(`your-domain.com`)"
  - "traefik.http.routers.n8n.tls=true"
```

### Database Scaling
For high-traffic deployments, consider PostgreSQL:
```yaml
# Add to docker-compose.yml
services:
  postgres:
    image: postgres:15
    environment:
      POSTGRES_DB: n8n
      POSTGRES_USER: n8n
      POSTGRES_PASSWORD: your_password
    volumes:
      - postgres_data:/var/lib/postgresql/data
```

### Backup Strategy
```bash
# Backup data directory
tar -czf n8n_backup_$(date +%Y%m%d).tar.gz n8n_data/

# Backup database (if using PostgreSQL)
docker compose exec postgres pg_dump -U n8n n8n > backup.sql
```

## 📚 Additional Resources

- [n8n Official Documentation](https://docs.n8n.io/)
- [Docker Installation Guide](https://docs.n8n.io/hosting/installation/docker/)
- [Environment Variables Reference](https://docs.n8n.io/hosting/configuration/environment-variables/)
- [Security Best Practices](https://docs.n8n.io/hosting/configuration/environment-variables/security/)

## 🎯 What You Get

After following this guide, you'll have:
- ✅ No more encryption key warnings
- ✅ Proper file permissions
- ✅ Task runners enabled and configured
- ✅ Production-grade security settings
- ✅ Persistent data storage
- ✅ Health monitoring
- ✅ Easy backup and restore
- ✅ Scalable architecture ready for production

Now you can focus on building workflows instead of babysitting container warnings! 🚀
