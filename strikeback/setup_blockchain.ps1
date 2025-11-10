# PowerShell script to set up blockchain development environment

Write-Host "Setting up Blockchain Development Environment..." -ForegroundColor Green

# Check if Node.js is installed
if (-not (Get-Command node -ErrorAction SilentlyContinue)) {
    Write-Host "ERROR: Node.js is not installed. Please install Node.js first." -ForegroundColor Red
    exit 1
}

Write-Host "Node.js found: $(node --version)" -ForegroundColor Green

# Install npm dependencies
Write-Host "`nInstalling npm dependencies..." -ForegroundColor Yellow
npm install

# Check if Ganache is running
Write-Host "`nChecking Ganache connection..." -ForegroundColor Yellow
try {
    $response = Invoke-WebRequest -Uri "http://127.0.0.1:7545" -Method GET -TimeoutSec 2 -ErrorAction Stop
    Write-Host "Ganache is running!" -ForegroundColor Green
} catch {
    Write-Host "WARNING: Ganache is not running on port 7545." -ForegroundColor Yellow
    Write-Host "Please start Ganache before deploying contracts." -ForegroundColor Yellow
}

# Compile contracts
Write-Host "`nCompiling smart contracts..." -ForegroundColor Yellow
npx truffle compile

if ($LASTEXITCODE -eq 0) {
    Write-Host "Contracts compiled successfully!" -ForegroundColor Green
    
    # Ask if user wants to deploy
    $deploy = Read-Host "`nDeploy contracts to Ganache? (y/n)"
    if ($deploy -eq "y" -or $deploy -eq "Y") {
        Write-Host "`nDeploying contracts..." -ForegroundColor Yellow
        npx truffle migrate --network development
        
        if ($LASTEXITCODE -eq 0) {
            Write-Host "`nContracts deployed successfully!" -ForegroundColor Green
            Write-Host "`nCopy the contract address from above and use it in the Flutter app." -ForegroundColor Cyan
        }
    }
} else {
    Write-Host "Contract compilation failed!" -ForegroundColor Red
}

Write-Host "`nSetup complete!" -ForegroundColor Green

