# PowerShell script to build and push Docker images to GCR

param(
    [Parameter(Mandatory=$false)]
    [string]$ProjectId = $env:GCP_PROJECT_ID,
    
    [Parameter(Mandatory=$false)]
    [string]$Version = "latest"
)

# Colors for output
$ErrorActionPreference = "Stop"

Write-Host "==================================" -ForegroundColor Cyan
Write-Host "Build and Push Docker Images" -ForegroundColor Cyan
Write-Host "==================================" -ForegroundColor Cyan
Write-Host ""

# Check if project ID is provided
if (-not $ProjectId) {
    Write-Host "Error: GCP Project ID is required" -ForegroundColor Red
    Write-Host "Usage: .\build-and-push.ps1 -ProjectId YOUR_PROJECT_ID [-Version v1.0]" -ForegroundColor Yellow
    Write-Host "Or set environment variable: `$env:GCP_PROJECT_ID='YOUR_PROJECT_ID'" -ForegroundColor Yellow
    exit 1
}

Write-Host "Project ID: $ProjectId" -ForegroundColor Green
Write-Host "Version: $Version" -ForegroundColor Green
Write-Host ""

# Check if Docker is running
Write-Host "Checking Docker..." -ForegroundColor Yellow
try {
    docker ps | Out-Null
    Write-Host "✓ Docker is running" -ForegroundColor Green
} catch {
    Write-Host "✗ Docker is not running. Please start Docker Desktop." -ForegroundColor Red
    exit 1
}
Write-Host ""

# Configure Docker for GCR
Write-Host "Configuring Docker for GCR..." -ForegroundColor Yellow
try {
    gcloud auth configure-docker gcr.io --quiet
    Write-Host "✓ Docker configured for GCR" -ForegroundColor Green
} catch {
    Write-Host "✗ Failed to configure Docker for GCR" -ForegroundColor Red
    exit 1
}
Write-Host ""

# Build backend
Write-Host "Building backend image..." -ForegroundColor Yellow
Write-Host "Image: gcr.io/$ProjectId/tempconv-backend:$Version" -ForegroundColor Cyan

Push-Location backend
try {
    docker build -t "gcr.io/$ProjectId/tempconv-backend:$Version" .
    Write-Host "✓ Backend image built successfully" -ForegroundColor Green
} catch {
    Write-Host "✗ Failed to build backend image" -ForegroundColor Red
    Pop-Location
    exit 1
} finally {
    Pop-Location
}
Write-Host ""

# Build frontend
Write-Host "Building frontend image..." -ForegroundColor Yellow
Write-Host "Image: gcr.io/$ProjectId/tempconv-frontend:$Version" -ForegroundColor Cyan

Push-Location frontend
try {
    docker build -t "gcr.io/$ProjectId/tempconv-frontend:$Version" .
    Write-Host "✓ Frontend image built successfully" -ForegroundColor Green
} catch {
    Write-Host "✗ Failed to build frontend image" -ForegroundColor Red
    Pop-Location
    exit 1
} finally {
    Pop-Location
}
Write-Host ""

# Push backend
Write-Host "Pushing backend image to GCR..." -ForegroundColor Yellow
try {
    docker push "gcr.io/$ProjectId/tempconv-backend:$Version"
    Write-Host "✓ Backend image pushed successfully" -ForegroundColor Green
} catch {
    Write-Host "✗ Failed to push backend image" -ForegroundColor Red
    exit 1
}
Write-Host ""

# Push frontend
Write-Host "Pushing frontend image to GCR..." -ForegroundColor Yellow
try {
    docker push "gcr.io/$ProjectId/tempconv-frontend:$Version"
    Write-Host "✓ Frontend image pushed successfully" -ForegroundColor Green
} catch {
    Write-Host "✗ Failed to push frontend image" -ForegroundColor Red
    exit 1
}
Write-Host ""

# Tag as latest if not already
if ($Version -ne "latest") {
    Write-Host "Tagging images as latest..." -ForegroundColor Yellow
    
    docker tag "gcr.io/$ProjectId/tempconv-backend:$Version" "gcr.io/$ProjectId/tempconv-backend:latest"
    docker tag "gcr.io/$ProjectId/tempconv-frontend:$Version" "gcr.io/$ProjectId/tempconv-frontend:latest"
    
    docker push "gcr.io/$ProjectId/tempconv-backend:latest"
    docker push "gcr.io/$ProjectId/tempconv-frontend:latest"
    
    Write-Host "✓ Images tagged and pushed as latest" -ForegroundColor Green
    Write-Host ""
}

# Summary
Write-Host "==================================" -ForegroundColor Cyan
Write-Host "Build and Push Complete!" -ForegroundColor Green
Write-Host "==================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Images pushed to GCR:" -ForegroundColor Cyan
Write-Host "  - gcr.io/$ProjectId/tempconv-backend:$Version" -ForegroundColor White
Write-Host "  - gcr.io/$ProjectId/tempconv-frontend:$Version" -ForegroundColor White
if ($Version -ne "latest") {
    Write-Host "  - gcr.io/$ProjectId/tempconv-backend:latest" -ForegroundColor White
    Write-Host "  - gcr.io/$ProjectId/tempconv-frontend:latest" -ForegroundColor White
}
Write-Host ""
Write-Host "Next steps:" -ForegroundColor Cyan
Write-Host "  1. Update k8s/deployment.yaml with your project ID" -ForegroundColor White
Write-Host "  2. Deploy to GKE: kubectl apply -f k8s/" -ForegroundColor White
Write-Host ""
