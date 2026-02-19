# PowerShell script to deploy application to GKE

param(
    [Parameter(Mandatory=$false)]
    [string]$ProjectId = $env:GCP_PROJECT_ID,
    
    [Parameter(Mandatory=$false)]
    [string]$ClusterName = "tempconv-cluster",
    
    [Parameter(Mandatory=$false)]
    [string]$Region = "us-central1"
)

$ErrorActionPreference = "Stop"

Write-Host "==================================" -ForegroundColor Cyan
Write-Host "Deploy to Google Kubernetes Engine" -ForegroundColor Cyan
Write-Host "==================================" -ForegroundColor Cyan
Write-Host ""

# Check if project ID is provided
if (-not $ProjectId) {
    Write-Host "Error: GCP Project ID is required" -ForegroundColor Red
    Write-Host "Usage: .\deploy-to-gke.ps1 -ProjectId YOUR_PROJECT_ID [-ClusterName name] [-Region region]" -ForegroundColor Yellow
    exit 1
}

Write-Host "Project ID: $ProjectId" -ForegroundColor Green
Write-Host "Cluster Name: $ClusterName" -ForegroundColor Green
Write-Host "Region: $Region" -ForegroundColor Green
Write-Host ""

# Set GCP project
Write-Host "Setting GCP project..." -ForegroundColor Yellow
try {
    gcloud config set project $ProjectId
    Write-Host "✓ Project set to $ProjectId" -ForegroundColor Green
} catch {
    Write-Host "✗ Failed to set project" -ForegroundColor Red
    exit 1
}
Write-Host ""

# Get cluster credentials
Write-Host "Getting cluster credentials..." -ForegroundColor Yellow
try {
    gcloud container clusters get-credentials $ClusterName --region=$Region
    Write-Host "✓ Credentials obtained" -ForegroundColor Green
} catch {
    Write-Host "✗ Failed to get credentials. Does cluster exist?" -ForegroundColor Red
    Write-Host "Create cluster with: gcloud container clusters create $ClusterName --region=$Region" -ForegroundColor Yellow
    exit 1
}
Write-Host ""

# Verify kubectl connection
Write-Host "Verifying cluster connection..." -ForegroundColor Yellow
try {
    $nodes = kubectl get nodes --no-headers 2>&1
    if ($LASTEXITCODE -eq 0) {
        $nodeCount = ($nodes | Measure-Object -Line).Lines
        Write-Host "✓ Connected to cluster with $nodeCount node(s)" -ForegroundColor Green
    } else {
        throw "kubectl connection failed"
    }
} catch {
    Write-Host "✗ Failed to connect to cluster" -ForegroundColor Red
    exit 1
}
Write-Host ""

# Update deployment.yaml with project ID
Write-Host "Updating Kubernetes manifests..." -ForegroundColor Yellow
$deploymentFile = "k8s\deployment.yaml"
if (Test-Path $deploymentFile) {
    $content = Get-Content $deploymentFile -Raw
    $content = $content -replace "PROJECT_ID", $ProjectId
    $content | Set-Content $deploymentFile
    Write-Host "✓ deployment.yaml updated with project ID" -ForegroundColor Green
} else {
    Write-Host "✗ deployment.yaml not found" -ForegroundColor Red
    exit 1
}
Write-Host ""

# Create namespace
Write-Host "Creating namespace..." -ForegroundColor Yellow
try {
    kubectl create namespace tempconv 2>$null
    Write-Host "✓ Namespace 'tempconv' created" -ForegroundColor Green
} catch {
    Write-Host "  Namespace already exists (OK)" -ForegroundColor Gray
}
Write-Host ""

# Apply ConfigMap
Write-Host "Applying ConfigMap..." -ForegroundColor Yellow
try {
    kubectl apply -f k8s\configmap.yaml
    Write-Host "✓ ConfigMap applied" -ForegroundColor Green
} catch {
    Write-Host "✗ Failed to apply ConfigMap" -ForegroundColor Red
    exit 1
}
Write-Host ""

# Apply Deployment
Write-Host "Deploying application..." -ForegroundColor Yellow
try {
    kubectl apply -f k8s\deployment.yaml
    Write-Host "✓ Deployment applied" -ForegroundColor Green
} catch {
    Write-Host "✗ Failed to apply deployment" -ForegroundColor Red
    exit 1
}
Write-Host ""

# Wait for pods to be ready
Write-Host "Waiting for pods to be ready..." -ForegroundColor Yellow
Write-Host "(This may take 2-3 minutes)" -ForegroundColor Gray
Write-Host ""

$timeout = 300  # 5 minutes
$elapsed = 0
$interval = 10

while ($elapsed -lt $timeout) {
    $pods = kubectl get pods -n tempconv --no-headers 2>&1
    if ($LASTEXITCODE -eq 0) {
        $runningCount = ($pods | Select-String "Running" | Measure-Object -Line).Lines
        $totalCount = ($pods | Measure-Object -Line).Lines
        
        Write-Host "  Pods running: $runningCount/$totalCount" -ForegroundColor Cyan
        
        if ($runningCount -eq $totalCount -and $totalCount -gt 0) {
            Write-Host "✓ All pods are running!" -ForegroundColor Green
            break
        }
    }
    
    Start-Sleep -Seconds $interval
    $elapsed += $interval
}

if ($elapsed -ge $timeout) {
    Write-Host "⚠ Timeout waiting for pods. Check status with: kubectl get pods -n tempconv" -ForegroundColor Yellow
}
Write-Host ""

# Get service information
Write-Host "Getting service information..." -ForegroundColor Yellow
Write-Host ""

$services = kubectl get svc -n tempconv --no-headers 2>&1
if ($LASTEXITCODE -eq 0) {
    Write-Host "Services:" -ForegroundColor Cyan
    kubectl get svc -n tempconv
} else {
    Write-Host "✗ Failed to get services" -ForegroundColor Red
}
Write-Host ""

# Get external IP
Write-Host "Waiting for external IP..." -ForegroundColor Yellow
Write-Host "(This may take 2-3 minutes)" -ForegroundColor Gray
Write-Host ""

$timeout = 300
$elapsed = 0
$externalIp = ""

while ($elapsed -lt $timeout) {
    $svc = kubectl get svc tempconv-frontend-service -n tempconv -o jsonpath='{.status.loadBalancer.ingress[0].ip}' 2>&1
    if ($svc -and $svc -ne "" -and $svc -notmatch "not found") {
        $externalIp = $svc
        Write-Host "✓ External IP assigned: $externalIp" -ForegroundColor Green
        break
    }
    
    Write-Host "  Waiting for external IP..." -ForegroundColor Gray
    Start-Sleep -Seconds $interval
    $elapsed += $interval
}

Write-Host ""

# Summary
Write-Host "==================================" -ForegroundColor Cyan
Write-Host "Deployment Complete!" -ForegroundColor Green
Write-Host "==================================" -ForegroundColor Cyan
Write-Host ""

if ($externalIp) {
    Write-Host "Application URL: http://$externalIp" -ForegroundColor Green
    Write-Host ""
    Write-Host "You can now access the Temperature Converter at:" -ForegroundColor Cyan
    Write-Host "  http://$externalIp" -ForegroundColor White
} else {
    Write-Host "External IP not yet assigned." -ForegroundColor Yellow
    Write-Host "Get it with: kubectl get svc tempconv-frontend-service -n tempconv" -ForegroundColor White
}
Write-Host ""

Write-Host "Useful commands:" -ForegroundColor Cyan
Write-Host "  View pods:     kubectl get pods -n tempconv" -ForegroundColor White
Write-Host "  View services: kubectl get svc -n tempconv" -ForegroundColor White
Write-Host "  View logs:     kubectl logs -n tempconv -l app=tempconv-backend" -ForegroundColor White
Write-Host "  Scale up:      kubectl scale deployment tempconv-backend --replicas=5 -n tempconv" -ForegroundColor White
Write-Host ""
