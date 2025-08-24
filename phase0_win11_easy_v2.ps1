Param(
  [string]$EnvName = "phase0",
  [string]$PyVersion = "3.11"
)
$ErrorActionPreference = "Stop"
function Need-Tool($name) { if (-not (Get-Command $name -ErrorAction SilentlyContinue)) { throw "未检测到 $name，请先安装后再运行本脚本。" } }
Write-Host "=== Phase 0 Windows 一键环境脚本 v2 ===" -ForegroundColor Cyan
Need-Tool "conda"; Need-Tool "git"
conda create -y -n $EnvName ("python=" + $PyVersion) | Out-Null
conda run -n $EnvName python -m pip install --upgrade pip
conda run -n $EnvName pip install pip-tools jupyterlab ipykernel
if (Test-Path ".\requirements.in") { conda run -n $EnvName pip-compile -o requirements.txt requirements.in }
if (Test-Path ".\requirements-dev.in") { conda run -n $EnvName pip-compile -o requirements-dev.txt requirements-dev.in }
if ((Test-Path ".\requirements.txt") -and (Test-Path ".\requirements-dev.txt")) {
  conda run -n $EnvName pip-sync requirements.txt requirements-dev.txt
} elseif (Test-Path ".\pyproject.toml") {
  conda run -n $EnvName pip install -e .[dev]
}
conda run -n $EnvName python -m ipykernel install --user --name $EnvName --display-name ("Python (" + $EnvName + ")")
if (-not (Test-Path ".\.env") -and (Test-Path ".\.env.example")) { Copy-Item ".\.env.example" ".\.env" }
Write-Host "=== 完成！在 VS Code 选择内核: Python ($EnvName) ===" -ForegroundColor Green
