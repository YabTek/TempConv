# PowerShell script to run the application locally with Docker Compose

Write-Host "==================================" -ForegroundColor Cyan
Write-Host "Starting Temperature Converter Locally" -ForegroundColor Cyan
Write-Host "==================================" -ForegroundColor Cyan
Write-Host ""

# Check if Docker is running
Write-Host "Checking Docker..." -ForegroundColor Yellow
try {
    docker ps | Out-Null
    Write-Host "✓ Docker is running" -ForegroundColor Green
} catch {
    Write-Host "✗ Docker is not running" -ForegroundColor Red
    Write-Host "Please start Docker Desktop and try again" -ForegroundColor Yellow
    exit 1
}
Write-Host ""

# Check if docker-compose.yml exists
if (-not (Test-Path "docker-compose.yml")) {
    Write-Host "✗ docker-compose.yml not found" -ForegroundColor Red
    Write-Host "Please run this script from the project root directory" -ForegroundColor Yellow
    exit 1
}

Write-Host "Starting services with Docker Compose..." -ForegroundColor Yellow
Write-Host "This will:" -ForegroundColor Cyan
Write-Host "  1. Build backend and frontend images" -ForegroundColor White
Write-Host "  2. Start both services" -ForegroundColor White
Write-Host "  3. Expose ports:" -ForegroundColor White
Write-Host "     - Backend gRPC: localhost:50051" -ForegroundColor White
Write-Host "     - Frontend Web: http://localhost:8080" -ForegroundColor White
Write-Host ""
Write-Host "Press Ctrl+C to stop the services" -ForegroundColor Yellow
Write-Host ""

# Run docker-compose
docker-compose up --build

Write-Host ""
Write-Host "Services stopped" -ForegroundColor Yellow
Write-Host ""
Write-Host "To remove containers and volumes, run:" -ForegroundColor Cyan
Write-Host "  docker-compose down -v" -ForegroundColor White
Write-Host ""
