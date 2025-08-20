# n8n Setup Script for Windows PowerShell
# This script sets up a production-ready n8n instance with proper security

Write-Host "🚀 Setting up n8n with production-grade configuration..." -ForegroundColor Green

# Check if Docker is running
try {
    docker version | Out-Null
    Write-Host "✅ Docker is running" -ForegroundColor Green
} catch {
    Write-Host "❌ Docker is not running. Please start Docker Desktop first." -ForegroundColor Red
    exit 1
}

# Check if Docker Compose is available
try {
    docker compose version | Out-Null
    Write-Host "✅ Docker Compose is available" -ForegroundColor Green
} catch {
    try {
        docker-compose --version | Out-Null
        Write-Host "✅ Docker Compose (legacy) is available" -ForegroundColor Green
    } catch {
        Write-Host "❌ Docker Compose is not available. Please install Docker Compose." -ForegroundColor Red
        exit 1
    }
}

# Create data directories
Write-Host "📁 Creating data directories..." -ForegroundColor Yellow
if (!(Test-Path "n8n_data")) {
    New-Item -ItemType Directory -Path "n8n_data" | Out-Null
}
if (!(Test-Path "n8n_logs")) {
    New-Item -ItemType Directory -Path "n8n_logs" | Out-Null
}

# Generate encryption key if .env doesn't exist
if (!(Test-Path ".env")) {
    Write-Host "🔑 Generating encryption key..." -ForegroundColor Yellow

    # Generate random hex string (32 characters = 16 bytes)
    $bytes = New-Object Byte[] 16
    $rng = [System.Security.Cryptography.RandomNumberGenerator]::Create()
    $rng.GetBytes($bytes)
    $encryptionKey = [System.BitConverter]::ToString($bytes).Replace("-", "").ToLower()

    # Create .env file
    @"
# n8n Environment Configuration
N8N_ENCRYPTION_KEY=$encryptionKey

# Optional: Uncomment and configure these as needed
# N8N_LICENSE_KEY=your_license_key_here
# SMTP_USER=your_email@gmail.com
# SMTP_PASS=your_app_password
# N8N_WEBHOOK_URL=https://your-domain.com/
"@ | Out-File -FilePath ".env" -Encoding UTF8

    Write-Host "✅ Created .env file with generated encryption key" -ForegroundColor Green
    Write-Host "🔐 Encryption key: $encryptionKey" -ForegroundColor Cyan
} else {
    Write-Host "✅ .env file already exists" -ForegroundColor Green
}

# Set proper permissions on data directory (Windows equivalent)
Write-Host "🔒 Setting directory permissions..." -ForegroundColor Yellow
try {
    # Remove inheritance and set restrictive permissions
    $acl = Get-Acl "n8n_data"
    $acl.SetAccessRuleProtection($true, $false)
    $rule = New-Object System.Security.AccessControl.FileSystemAccessRule("SYSTEM", "FullControl", "ContainerInherit,ObjectInherit", "None", "Allow")
    $acl.AddAccessRule($rule)
    $rule = New-Object System.Security.AccessControl.FileSystemAccessRule("Administrators", "FullControl", "ContainerInherit,ObjectInherit", "None", "Allow")
    $acl.AddAccessRule($rule)
    $rule = New-Object System.Security.AccessControl.FileSystemAccessRule("Users", "ReadAndExecute", "ContainerInherit,ObjectInherit", "None", "Allow")
    $acl.AddAccessRule($rule)
    Set-Acl "n8n_data" $acl

    $acl = Get-Acl "n8n_logs"
    $acl.SetAccessRuleProtection($true, $false)
    $rule = New-Object System.Security.AccessControl.FileSystemAccessRule("SYSTEM", "FullControl", "ContainerInherit,ObjectInherit", "None", "Allow")
    $acl.AddAccessRule($rule)
    $rule = New-Object System.Security.AccessControl.FileSystemAccessRule("Administrators", "FullControl", "ContainerInherit,ObjectInherit", "None", "Allow")
    $acl.AddAccessRule($rule)
    $rule = New-Object System.Security.AccessControl.FileSystemAccessRule("Users", "ReadAndExecute", "ContainerInherit,ObjectInherit", "None", "Allow")
    $acl.AddAccessRule($rule)
    Set-Acl "n8n_logs" $acl

    Write-Host "✅ Set restrictive directory permissions" -ForegroundColor Green
} catch {
    Write-Host "⚠️  Could not set restrictive permissions (this is normal on some Windows setups)" -ForegroundColor Yellow
}

# Start n8n
Write-Host "🚀 Starting n8n..." -ForegroundColor Yellow
try {
    docker compose up -d
    Write-Host "✅ n8n started successfully" -ForegroundColor Green
} catch {
    try {
        docker-compose up -d
        Write-Host "✅ n8n started successfully (legacy compose)" -ForegroundColor Green
    } catch {
        Write-Host "❌ Failed to start n8n. Check the error above." -ForegroundColor Red
        exit 1
    }
}

Write-Host ""
Write-Host "🎉 n8n is starting up!" -ForegroundColor Green
Write-Host "📊 Check status: docker compose ps" -ForegroundColor White
Write-Host "📝 View logs: docker compose logs -f" -ForegroundColor White
Write-Host "🌐 Access UI: http://localhost:5678" -ForegroundColor White
Write-Host ""
Write-Host "🔐 Your encryption key is saved in .env" -ForegroundColor Cyan
Write-Host "📁 Data is stored in ./n8n_data" -ForegroundColor Cyan
Write-Host ""
Write-Host "To stop n8n: docker compose down" -ForegroundColor White
Write-Host "To restart: docker compose restart" -ForegroundColor White
Write-Host ""
Write-Host "Press any key to continue..."
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
