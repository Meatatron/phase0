Param(
  [string]$EnvName = "phase0",
  [string]$PyVersion = "3.11"
)

$ErrorActionPreference = "Stop"

function Need-Tool($name) {
  if (-not (Get-Command $name -ErrorAction SilentlyContinue)) {
    throw "Tool not found: $name. Please install it and re-run this script."
  }
}

Write-Host "=== Phase 0 Windows One-Click Setup v3 (ASCII) ==="

# 1) Check prerequisites
Need-Tool "conda"
Need-Tool "git"
Write-Host "[OK] conda and git are available."

# 2) Create and prepare Conda environment
Write-Host ">>> Creating conda env: $EnvName (python=$PyVersion)"
conda create -y -n $EnvName ("python=" + $PyVersion) | Out-Null

Write-Host ">>> Upgrading pip and installing base tools"
conda run -n $EnvName python -m pip install --upgrade pip
conda run -n $EnvName pip install pip-tools jupyterlab ipykernel

# 3) Lock and sync dependencies
if (Test-Path ".\requirements.in") {
  Write-Host ">>> Generating requirements.txt via pip-compile"
  conda run -n $EnvName pip-compile -o requirements.txt requirements.in
}
if (Test-Path ".\requirements-dev.in") {
  Write-Host ">>> Generating requirements-dev.txt via pip-compile"
  conda run -n $EnvName pip-compile -o requirements-dev.txt requirements-dev.in
}

if ((Test-Path ".\requirements.txt") -and (Test-Path ".\requirements-dev.txt")) {
  Write-Host ">>> Installing via pip-sync"
  conda run -n $EnvName pip-sync requirements.txt requirements-dev.txt
} elseif (Test-Path ".\pyproject.toml") {
  Write-Host ">>> Found pyproject.toml; installing editable project with dev extras"
  conda run -n $EnvName pip install -e .[dev]
} else {
  Write-Host ">>> No lock files or pyproject found; skipping dependency sync"
}

# 4) Register Jupyter kernel
Write-Host ">>> Registering Jupyter kernel: Python ($EnvName)"
conda run -n $EnvName python -m ipykernel install --user --name $EnvName --display-name ("Python (" + $EnvName + ")")

# 5) Copy .env.example to .env if needed
if ((-not (Test-Path ".\.env")) -and (Test-Path ".\.env.example")) {
  Copy-Item ".\.env.example" ".\.env"
  Write-Host ">>> Copied .env.example to .env"
}

Write-Host "=== DONE. In VS Code, select Kernel: Python ($EnvName). ==="
