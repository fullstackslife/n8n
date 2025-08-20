#!/bin/bash

# n8n Setup Script
# This script sets up a production-ready n8n instance with proper security

set -e

echo "🚀 Setting up n8n with production-grade configuration..."

# Check if Docker and Docker Compose are installed
if ! command -v docker &> /dev/null; then
    echo "❌ Docker is not installed. Please install Docker first."
    exit 1
fi

if ! command -v docker-compose &> /dev/null && ! docker compose version &> /dev/null; then
    echo "❌ Docker Compose is not installed. Please install Docker Compose first."
    exit 1
fi

# Create data directories
echo "📁 Creating data directories..."
mkdir -p n8n_data
mkdir -p n8n_logs

# Generate encryption key if not exists
if [ ! -f .env ]; then
    echo "🔑 Generating encryption key..."
    ENCRYPTION_KEY=$(openssl rand -hex 32)

    # Create .env file
    cat > .env << EOF
# n8n Environment Configuration
N8N_ENCRYPTION_KEY=${ENCRYPTION_KEY}

# Optional: Uncomment and configure these as needed
# N8N_LICENSE_KEY=your_license_key_here
# SMTP_USER=your_email@gmail.com
# SMTP_PASS=your_app_password
# N8N_WEBHOOK_URL=https://your-domain.com/
EOF

    echo "✅ Created .env file with generated encryption key"
    echo "🔐 Encryption key: ${ENCRYPTION_KEY}"
else
    echo "✅ .env file already exists"
fi

# Set proper permissions on data directory
echo "🔒 Setting proper permissions..."
chmod 700 n8n_data
chmod 700 n8n_logs

# If config file exists, set proper permissions
if [ -f n8n_data/config ]; then
    chmod 600 n8n_data/config
    echo "✅ Set config file permissions to 600"
fi

# Start n8n
echo "🚀 Starting n8n..."
if command -v docker-compose &> /dev/null; then
    docker-compose up -d
else
    docker compose up -d
fi

echo ""
echo "🎉 n8n is starting up!"
echo "📊 Check status: docker compose ps"
echo "📝 View logs: docker compose logs -f"
echo "🌐 Access UI: http://localhost:5678"
echo ""
echo "🔐 Your encryption key is saved in .env"
echo "📁 Data is stored in ./n8n_data"
echo ""
echo "To stop n8n: docker compose down"
echo "To restart: docker compose restart"
