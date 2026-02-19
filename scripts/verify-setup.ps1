# PowerShell script to verify all required tools are installed

Write-Host "==================================" -ForegroundColor Cyan
Write-Host "Temperature Converter - Setup Verification" -ForegroundColor Cyan
Write-Host "==================================" -ForegroundColor Cyan
Write-Host ""

$allInstalled = $true

# Check Docker
Write-Host "Checking Docker..." -ForegroundColor Yellow
try {
    $dockerVersion = docker --version 2>&1
    if ($LASTEXITCODE -eq 0) {
        Write-Host "  ✓ Docker: $dockerVersion" -ForegroundColor Green
        
        # Check if Docker daemon is running
        $dockerPS = docker ps 2>&1
        if ($LASTEXITCODE -eq 0) {
            Write-Host "  ✓ Docker daemon is running" -ForegroundColor Green
        } else {
            Write-Host "  ⚠ Docker is installed but daemon is not running" -ForegroundColor Yellow
            Write-Host "    Please start Docker Desktop" -ForegroundColor Yellow
        }
    } else {
        throw "Docker not found"
    }
} catch {
    Write-Host "  ✗ Docker is NOT installed" -ForegroundColor Red
    $allInstalled = $false
}
Write-Host ""

# Check kubectl
Write-Host "Checking kubectl..." -ForegroundColor Yellow
try {
    $kubectlVersion = kubectl version --client --short 2>&1 | Select-Object -First 1
    if ($LASTEXITCODE -eq 0) {
        Write-Host "  ✓ kubectl: $kubectlVersion" -ForegroundColor Green
    } else {
        throw "kubectl not found"
    }
} catch {
    Write-Host "  ✗ kubectl is NOT installed" -ForegroundColor Red
    $allInstalled = $false
}
Write-Host ""

# Check gcloud
Write-Host "Checking Google Cloud SDK..." -ForegroundColor Yellow
try {
    $gcloudVersion = gcloud --version 2>&1 | Select-Object -First 1
    if ($LASTEXITCODE -eq 0) {
        Write-Host "  ✓ gcloud: $gcloudVersion" -ForegroundColor Green
        
        # Check authentication
        $gcloudAuth = gcloud auth list --filter=status:ACTIVE --format="value(account)" 2>&1
        if ($gcloudAuth -and $gcloudAuth -notmatch "ERROR") {
            Write-Host "  ✓ Authenticated as: $gcloudAuth" -ForegroundColor Green
        } else {
            Write-Host "  ⚠ gcloud is installed but not authenticated" -ForegroundColor Yellow
            Write-Host "    Run: gcloud auth login" -ForegroundColor Yellow
        }
    } else {
        throw "gcloud not found"
    }
} catch {
    Write-Host "  ✗ gcloud is NOT installed" -ForegroundColor Red
    $allInstalled = $false
}
Write-Host ""

# Check gke-gcloud-auth-plugin
Write-Host "Checking gke-gcloud-auth-plugin..." -ForegroundColor Yellow
try {
    $gkePluginVersion = gke-gcloud-auth-plugin --version 2>&1
    if ($LASTEXITCODE -eq 0) {
        Write-Host "  ✓ gke-gcloud-auth-plugin: $gkePluginVersion" -ForegroundColor Green
    } else {
        throw "gke-gcloud-auth-plugin not found"
    }
} catch {
    Write-Host "  ✗ gke-gcloud-auth-plugin is NOT installed" -ForegroundColor Red
    Write-Host "    Run: gcloud components install gke-gcloud-auth-plugin" -ForegroundColor Yellow
    $allInstalled = $false
}
Write-Host ""

# Check k6
Write-Host "Checking k6..." -ForegroundColor Yellow
try {
    $k6Version = k6 version 2>&1
    if ($LASTEXITCODE -eq 0) {
        Write-Host "  ✓ k6: $k6Version" -ForegroundColor Green
    } else {
        throw "k6 not found"
    }
} catch {
    Write-Host "  ✗ k6 is NOT installed" -ForegroundColor Red
    $allInstalled = $false
}
Write-Host ""

# Optional tools
Write-Host "==================================" -ForegroundColor Cyan
Write-Host "Optional Tools (for development):" -ForegroundColor Cyan
Write-Host "==================================" -ForegroundColor Cyan
Write-Host ""

# Check Go
Write-Host "Checking Go..." -ForegroundColor Yellow
try {
    $goVersion = go version 2>&1
    if ($LASTEXITCODE -eq 0) {
        Write-Host "  ✓ Go: $goVersion" -ForegroundColor Green
    } else {
        throw "Go not found"
    }
} catch {
    Write-Host "  - Go is not installed (optional)" -ForegroundColor Gray
}
Write-Host ""

# Check Flutter
Write-Host "Checking Flutter..." -ForegroundColor Yellow
try {
    $flutterVersion = flutter --version 2>&1 | Select-Object -First 1
    if ($LASTEXITCODE -eq 0) {
        Write-Host "  ✓ Flutter: $flutterVersion" -ForegroundColor Green
    } else {
        throw "Flutter not found"
    }
} catch {
    Write-Host "  - Flutter is not installed (optional)" -ForegroundColor Gray
}
Write-Host ""

# Check protoc
Write-Host "Checking Protocol Buffers Compiler..." -ForegroundColor Yellow
try {
    $protocVersion = protoc --version 2>&1
    if ($LASTEXITCODE -eq 0) {
        Write-Host "  ✓ protoc: $protocVersion" -ForegroundColor Green
    } else {
        throw "protoc not found"
    }
} catch {
    Write-Host "  - protoc is not installed (optional)" -ForegroundColor Gray
}
Write-Host ""

# Summary
Write-Host "==================================" -ForegroundColor Cyan
Write-Host "Summary" -ForegroundColor Cyan
Write-Host "==================================" -ForegroundColor Cyan
Write-Host ""

if ($allInstalled) {
    Write-Host "✓ All required tools are installed!" -ForegroundColor Green
    Write-Host ""
    Write-Host "Next steps:" -ForegroundColor Cyan
    Write-Host "  1. Run local development: docker-compose up --build" -ForegroundColor White
    Write-Host "  2. Deploy to GKE: See DEPLOYMENT.md" -ForegroundColor White
    Write-Host "  3. Run tests: k6 run k6/smoke-test.js" -ForegroundColor White
} else {
    Write-Host "✗ Some required tools are missing" -ForegroundColor Red
    Write-Host ""
    Write-Host "Please install missing tools using:" -ForegroundColor Yellow
    Write-Host "  - See SETUP-WINDOWS.md for detailed instructions" -ForegroundColor White
    Write-Host "  - Or run: choco install docker-desktop kubernetes-cli gcloudsdk k6" -ForegroundColor White
}
Write-Host ""
