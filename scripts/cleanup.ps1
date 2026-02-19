# PowerShell script to cleanup GKE resources

param(
    [Parameter(Mandatory=$false)]
    [string]$ProjectId = $env:GCP_PROJECT_ID,
    
    [Parameter(Mandatory=$false)]
    [string]$ClusterName = "tempconv-cluster",
    
    [Parameter(Mandatory=$false)]
    [string]$Region = "us-central1",
    
    [Parameter(Mandatory=$false)]
    [switch]$DeleteCluster,
    
    [Parameter(Mandatory=$false)]
    [switch]$DeleteImages
)

$ErrorActionPreference = "Continue"

Write-Host "==================================" -ForegroundColor Cyan
Write-Host "Cleanup GKE Resources" -ForegroundColor Cyan
Write-Host "==================================" -ForegroundColor Cyan
Write-Host ""

# Check if project ID is provided
if (-not $ProjectId) {
    Write-Host "Error: GCP Project ID is required" -ForegroundColor Red
    Write-Host "Usage: .\cleanup.ps1 -ProjectId YOUR_PROJECT_ID [-DeleteCluster] [-DeleteImages]" -ForegroundColor Yellow
    exit 1
}

Write-Host "Project ID: $ProjectId" -ForegroundColor Green
Write-Host "Cluster Name: $ClusterName" -ForegroundColor Green
Write-Host "Region: $Region" -ForegroundColor Green
Write-Host ""

# Confirm deletion
Write-Host "This will delete the following resources:" -ForegroundColor Yellow
Write-Host "  - Kubernetes namespace 'tempconv' and all resources in it" -ForegroundColor White
if ($DeleteCluster) {
    Write-Host "  - GKE cluster '$ClusterName'" -ForegroundColor White
}
if ($DeleteImages) {
    Write-Host "  - Docker images in GCR" -ForegroundColor White
}
Write-Host ""

$confirmation = Read-Host "Are you sure you want to continue? (yes/no)"
if ($confirmation -ne "yes") {
    Write-Host "Cleanup cancelled" -ForegroundColor Yellow
    exit 0
}
Write-Host ""

# Set GCP project
Write-Host "Setting GCP project..." -ForegroundColor Yellow
gcloud config set project $ProjectId
Write-Host ""

# Delete Kubernetes resources
Write-Host "Deleting Kubernetes resources..." -ForegroundColor Yellow
try {
    # Get cluster credentials first
    gcloud container clusters get-credentials $ClusterName --region=$Region 2>$null
    
    # Delete namespace (this deletes all resources in it)
    kubectl delete namespace tempconv --timeout=60s 2>$null
    Write-Host "✓ Namespace 'tempconv' deleted" -ForegroundColor Green
} catch {
    Write-Host "  Namespace not found or already deleted" -ForegroundColor Gray
}
Write-Host ""

# Delete cluster if requested
if ($DeleteCluster) {
    Write-Host "Deleting GKE cluster..." -ForegroundColor Yellow
    Write-Host "(This will take 5-10 minutes)" -ForegroundColor Gray
    try {
        gcloud container clusters delete $ClusterName --region=$Region --quiet
        Write-Host "✓ Cluster '$ClusterName' deleted" -ForegroundColor Green
    } catch {
        Write-Host "✗ Failed to delete cluster" -ForegroundColor Red
    }
    Write-Host ""
}

# Delete images if requested
if ($DeleteImages) {
    Write-Host "Deleting Docker images from GCR..." -ForegroundColor Yellow
    
    $images = @(
        "gcr.io/$ProjectId/tempconv-backend",
        "gcr.io/$ProjectId/tempconv-frontend"
    )
    
    foreach ($image in $images) {
        try {
            # Delete all tags for this image
            gcloud container images delete $image --quiet 2>$null
            Write-Host "✓ Deleted $image" -ForegroundColor Green
        } catch {
            Write-Host "  Image not found: $image" -ForegroundColor Gray
        }
    }
    Write-Host ""
}

# Summary
Write-Host "==================================" -ForegroundColor Cyan
Write-Host "Cleanup Complete!" -ForegroundColor Green
Write-Host "==================================" -ForegroundColor Cyan
Write-Host ""

if ($DeleteCluster) {
    Write-Host "The GKE cluster and all resources have been deleted." -ForegroundColor Green
} else {
    Write-Host "The application has been removed from the cluster." -ForegroundColor Green
    Write-Host "The cluster itself is still running." -ForegroundColor Yellow
    Write-Host ""
    Write-Host "To delete the cluster, run:" -ForegroundColor Cyan
    Write-Host "  .\cleanup.ps1 -ProjectId $ProjectId -DeleteCluster" -ForegroundColor White
}
Write-Host ""

if ($DeleteImages) {
    Write-Host "Docker images have been deleted from GCR." -ForegroundColor Green
} else {
    Write-Host "Docker images are still in GCR." -ForegroundColor Yellow
    Write-Host ""
    Write-Host "To delete images, run:" -ForegroundColor Cyan
    Write-Host "  .\cleanup.ps1 -ProjectId $ProjectId -DeleteImages" -ForegroundColor White
}
Write-Host ""
