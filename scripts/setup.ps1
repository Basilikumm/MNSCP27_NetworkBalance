#requires -Version 5.1
<#
.SYNOPSIS
    Set up the project environment on Windows (PowerShell).
.DESCRIPTION
    Creates .venv, installs dependencies, and configures Git for notebooks.
    Run from anywhere: the script locates the repository root itself.
#>

$ErrorActionPreference = "Stop"

# Move to the repository root (parent of the scripts/ folder).
$RepoRoot = Split-Path -Parent $PSScriptRoot
Set-Location $RepoRoot

Write-Host "Repository root: $RepoRoot"

# 1. Check that Python is available.
$Python = Get-Command python -ErrorAction SilentlyContinue
if (-not $Python) {
    Write-Error "Python was not found on PATH. Install Python 3.12+ and re-run."
    exit 1
}

Write-Host "Using Python: $(& python --version)"

# 2. Create the virtual environment if it does not already exist.
if (-not (Test-Path ".\.venv\Scripts\python.exe")) {
    Write-Host "Creating .venv ..."
    python -m venv .venv
} else {
    Write-Host ".venv already exists, reusing it."
}

# Use the venv's python directly instead of activating, which avoids
# execution-policy issues with Activate.ps1.
$VenvPython = ".\.venv\Scripts\python.exe"

# 3. Install dependencies.
Write-Host "Upgrading pip ..."
& $VenvPython -m pip install --upgrade pip

if (Test-Path "requirements.txt") {
    Write-Host "Installing requirements.txt ..."
    & $VenvPython -m pip install -r requirements.txt
}

Write-Host "Installing the package in editable mode ..."
& $VenvPython -m pip install -e .

# 4. Configure Git for Jupyter notebooks.
Write-Host "Configuring nbdime for Git ..."
& $VenvPython -m nbdime config-git --enable

Write-Host "Configuring nbstripout for Git ..."
& $VenvPython -m nbstripout --install --attributes .gitattributes

Write-Host ""
Write-Host "Setup complete."
Write-Host "In VS Code, run 'Python: Select Interpreter' and choose:"
Write-Host "    $RepoRoot\.venv\Scripts\python.exe"
