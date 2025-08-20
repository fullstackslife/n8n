# n8n Local Development with Tailscale Access

This guide shows you how to run n8n locally from the source code and make it accessible via Tailscale for development and testing.

## 🚀 **Quick Start Options**

### Option 1: Run from Source (Recommended for Development)
```bash
# Install dependencies
pnpm install

# Build the project
pnpm build

# Start n8n locally
pnpm start
```

### Option 2: Use Docker with Tailscale Optimization
```powershell
# Run the Tailscale setup script
.\setup-n8n-tailscale.ps1
```

### Option 3: Manual Docker Setup
```bash
# Use the Tailscale-optimized compose file
docker compose -f docker-compose.tailscale.yml up -d
```

## 🔧 **Source-Based Development**

### Prerequisites
- Node.js 22.16+
- pnpm 10.2.1+
- Tailscale installed and running

### Step-by-Step Setup

1. **Install Dependencies**
   ```bash
   pnpm install
   ```

2. **Build the Project**
   ```bash
   pnpm build
   ```

3. **Start n8n**
   ```bash
   # Standard start
   pnpm start

   # With tunnel for external access
   pnpm start:tunnel

   # Backend only (for API development)
   pnpm dev:be

   # Frontend only (for UI development)
   pnpm dev:fe
   ```

4. **Access via Tailscale**
   - Get your Tailscale IP: `tailscale status`
   - Access n8n at: `http://YOUR_TAILSCALE_IP:5678`

### Environment Configuration for Source Development

Create a `.env` file in the root directory:

```bash
# Database configuration
DB_TYPE=sqlite
DB_SQLITE_DATABASE=./n8n_data/database.sqlite

# Security
N8N_ENCRYPTION_KEY=your_32_character_hex_string_here

# Server configuration
N8N_HOST=0.0.0.0  # Bind to all interfaces for Tailscale
N8N_PORT=5678
N8N_PROTOCOL=http

# Development settings
N8N_LOG_LEVEL=info
N8N_DIAGNOSTICS_ENABLED=false

# Optional: Enable task runners
N8N_RUNNERS_ENABLED=true
N8N_RUNNERS_MODE=internal
```

## 🐳 **Docker-Based Deployment with Tailscale**

### What Makes the Tailscale Setup Special

1. **Network Binding**: Binds to `0.0.0.0:5678` for all interface access
2. **Tailscale IP Detection**: Automatically detects and configures your Tailscale IP
3. **Webhook Configuration**: Sets proper webhook URLs for Tailscale access
4. **Security Hardening**: All the production security features we configured earlier

### Running the Tailscale Setup

```powershell
# Run the automated setup
.\setup-n8n-tailscale.ps1
```

This script will:
- ✅ Detect if Tailscale is running
- ✅ Get your Tailscale IP address
- ✅ Generate a secure encryption key
- ✅ Create necessary directories with proper permissions
- ✅ Start n8n with Tailscale-optimized configuration
- ✅ Show you both local and Tailscale access URLs

### Manual Docker Commands

```bash
# Start with Tailscale config
docker compose -f docker-compose.tailscale.yml up -d

# View logs
docker compose -f docker-compose.tailscale.yml logs -f

# Stop
docker compose -f docker-compose.tailscale.yml down

# Restart
docker compose -f docker-compose.tailscale.yml restart
```

## 🌐 **Accessing n8n via Tailscale**

### Local Access
- **URL**: `http://localhost:5678`
- **Use Case**: Development, testing, local workflows

### Tailscale Network Access
- **URL**: `http://YOUR_TAILSCALE_IP:5678`
- **Use Case**: Sharing with team members, remote access, webhook testing

### Finding Your Tailscale IP
```bash
# Check Tailscale status
tailscale status

# Or get just the IP
tailscale ip -4
```

## 🔒 **Security Considerations**

### For Development
- Bind to `0.0.0.0` only when needed for Tailscale
- Use strong encryption keys
- Consider enabling authentication for team access

### For Production
- Use reverse proxy with HTTPS
- Enable MFA and user management
- Restrict access to trusted Tailscale nodes only

## 🚨 **Troubleshooting**

### Common Issues

1. **Port Already in Use**
   ```bash
   # Check what's using port 5678
   netstat -tulpn | grep 5678

   # Kill the process or change port in configuration
   ```

2. **Tailscale IP Not Detected**
   ```bash
   # Ensure Tailscale is running
   tailscale status

   # Restart Tailscale if needed
   sudo systemctl restart tailscaled
   ```

3. **Permission Denied Errors**
   ```bash
   # Fix directory permissions
   chmod 700 n8n_data n8n_logs
   chmod 600 n8n_data/config 2>/dev/null || true
   ```

4. **Build Errors**
   ```bash
   # Clean and rebuild
   pnpm clean
   pnpm install
   pnpm build
   ```

### Development vs Production

| Aspect | Development | Production |
|--------|-------------|------------|
| **Binding** | `0.0.0.0:5678` | `127.0.0.1:5678` + reverse proxy |
| **Security** | Basic | Full hardening |
| **Database** | SQLite | PostgreSQL |
| **Authentication** | Optional | Required |
| **HTTPS** | No | Yes (via reverse proxy) |

## 🔄 **Updating Tailscale Configuration**

If your Tailscale IP changes:

```powershell
# Re-run the setup script
.\setup-n8n-tailscale.ps1

# Or manually update .env
# TAILSCALE_IP=new_ip_address
```

## 📚 **Development Workflow**

### Typical Development Session

1. **Start Development Environment**
   ```bash
   pnpm dev
   ```

2. **Make Code Changes**
   - Edit TypeScript files in `packages/`
   - Frontend changes in `packages/frontend/editor-ui/`
   - Backend changes in `packages/cli/`

3. **Test Changes**
   - Access via `http://localhost:5678`
   - Share with team via `http://YOUR_TAILSCALE_IP:5678`

4. **Build and Deploy**
   ```bash
   pnpm build
   # Deploy to production
   ```

### Hot Reloading

The development setup includes:
- **TypeScript**: Automatic compilation on file changes
- **Frontend**: Hot module replacement
- **Backend**: Nodemon for automatic restarts

## 🎯 **Use Cases**

### Development Team
- Share n8n instance during development
- Test webhooks from external services
- Collaborate on workflow design

### Testing & QA
- Test n8n integrations
- Validate webhook endpoints
- Performance testing

### Demo & Presentations
- Show n8n capabilities to stakeholders
- Live workflow demonstrations
- Training sessions

## 🚀 **Next Steps**

1. **Choose Your Approach**: Source-based for development, Docker for deployment
2. **Run the Setup**: Use the appropriate script or commands
3. **Configure Access**: Set up Tailscale sharing if needed
4. **Start Building**: Create your first workflows!

## 📖 **Additional Resources**

- [n8n Development Guide](https://docs.n8n.io/contributing/development/)
- [Tailscale Documentation](https://tailscale.com/kb/)
- [Docker Compose Reference](https://docs.docker.com/compose/)
- [n8n API Documentation](https://docs.n8n.io/api/)

---

**Happy workflow building! 🎉**

Your n8n instance is now accessible both locally and via your Tailscale network, perfect for development, testing, and team collaboration.
