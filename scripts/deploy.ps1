
param(
    [string]$Profile = "cs361-dev",
    [string]$Region = "us-east-1",
    [string]$StackName = "cstu-room-booking-v5-dev",
    [switch]$Preview
)

$ErrorActionPreference = "Stop"
$env:AWS_PAGER = ""

$RootDir = Split-Path -Parent $PSScriptRoot

function Invoke-Checked {
    param(
        [string]$Command,
        [string[]]$Arguments
    )

    & $Command @Arguments

    if ($LASTEXITCODE -ne 0) {
        throw "$Command failed with exit code $LASTEXITCODE"
    }
}

Push-Location $RootDir

try {
    Write-Host "======================================" -ForegroundColor Cyan
    Write-Host " CSTU Room Booking - V5 Automation"
    Write-Host "======================================" -ForegroundColor Cyan

    # 1. Check required tools
    Write-Host "`n[1/5] Checking tools..." -ForegroundColor Cyan

    foreach ($Tool in @("py", "sam", "aws", "docker")) {
        if (-not (Get-Command $Tool -ErrorAction SilentlyContinue)) {
            throw "Required tool not found: $Tool"
        }
    }

    Invoke-Checked -Command "docker" -Arguments @(
        "info", "--format", "{{.ServerVersion}}"
    )

    # 2. Automated tests
    Write-Host "`n[2/5] Running automated tests..." -ForegroundColor Cyan

    Invoke-Checked -Command "py" -Arguments @(
        "-m", "unittest", "discover", "-s", "tests", "-v"
    )

    # 3. Validate SAM template
    Write-Host "`n[3/5] Validating SAM template..." -ForegroundColor Cyan

    Invoke-Checked -Command "sam" -Arguments @(
        "validate", "--lint",
        "-t", "infrastructure/template.yaml",
        "--region", $Region
    )

    # 4. Build Lambda functions
    Write-Host "`n[4/5] Building application..." -ForegroundColor Cyan

    Invoke-Checked -Command "sam" -Arguments @(
        "build", "--use-container",
        "-t", "infrastructure/template.yaml"
    )

    $BuiltTemplate = ".aws-sam/build/template.yaml"

    if (-not (Test-Path $BuiltTemplate)) {
        throw "Built SAM template was not found."
    }

    # 5. Deployment preview
    if ($Preview) {
        Write-Host "`n[5/5] Creating deployment preview..." -ForegroundColor Yellow

        Invoke-Checked -Command "aws" -Arguments @(
            "sts", "get-caller-identity",
            "--profile", $Profile,
            "--region", $Region,
            "--no-cli-pager"
        )

        # Ensure the existing stack is available.
        Invoke-Checked -Command "aws" -Arguments @(
            "cloudformation", "describe-stacks",
            "--stack-name", $StackName,
            "--profile", $Profile,
            "--region", $Region,
            "--query", "Stacks[0].StackStatus",
            "--output", "text",
            "--no-cli-pager"
        )

        Copy-Item "infrastructure/samconfig.toml" `
            ".aws-sam/build/samconfig.toml" -Force

        Invoke-Checked -Command "sam" -Arguments @(
            "deploy",
            "--template-file", $BuiltTemplate,
            "--config-file", "samconfig.toml",
            "--config-env", "default",
            "--stack-name", $StackName,
            "--profile", $Profile,
            "--region", $Region,
            "--capabilities", "CAPABILITY_IAM",
            "--resolve-s3",
            "--no-confirm-changeset",
            "--no-execute-changeset",
            "--no-fail-on-empty-changeset"
        )

        Write-Host "`nPreview completed." -ForegroundColor Green
        Write-Host "No change set was executed."
    }
    else {
        Write-Host "`n[5/5] Deployment preview skipped."
        Write-Host "No AWS deployment was performed."
    }

    Write-Host "`n======================================" -ForegroundColor Green
    Write-Host " V5 Automation completed successfully"
    Write-Host "======================================" -ForegroundColor Green
}
finally {
    Pop-Location
}
