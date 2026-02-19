@echo off
REM Batch script to verify all required tools are installed

echo ==================================
echo Temperature Converter - Setup Verification
echo ==================================
echo.

REM Check Docker
echo Checking Docker...
docker --version >nul 2>&1
if %errorlevel% equ 0 (
    echo   [OK] Docker is installed
    docker ps >nul 2>&1
    if %errorlevel% equ 0 (
        echo   [OK] Docker daemon is running
    ) else (
        echo   [WARNING] Docker is installed but daemon is not running
        echo   Please start Docker Desktop
    )
) else (
    echo   [ERROR] Docker is NOT installed
)
echo.

REM Check kubectl
echo Checking kubectl...
kubectl version --client --short >nul 2>&1
if %errorlevel% equ 0 (
    echo   [OK] kubectl is installed
) else (
    echo   [ERROR] kubectl is NOT installed
)
echo.

REM Check gcloud
echo Checking Google Cloud SDK...
gcloud --version >nul 2>&1
if %errorlevel% equ 0 (
    echo   [OK] gcloud is installed
) else (
    echo   [ERROR] gcloud is NOT installed
)
echo.

REM Check gke-gcloud-auth-plugin
echo Checking gke-gcloud-auth-plugin...
gke-gcloud-auth-plugin --version >nul 2>&1
if %errorlevel% equ 0 (
    echo   [OK] gke-gcloud-auth-plugin is installed
) else (
    echo   [ERROR] gke-gcloud-auth-plugin is NOT installed
    echo   Run: gcloud components install gke-gcloud-auth-plugin
)
echo.

REM Check k6
echo Checking k6...
k6 version >nul 2>&1
if %errorlevel% equ 0 (
    echo   [OK] k6 is installed
) else (
    echo   [ERROR] k6 is NOT installed
)
echo.

echo ==================================
echo Verification Complete
echo ==================================
echo.
echo See SETUP-WINDOWS.md for installation instructions
echo.

pause
