param(
  [ValidateSet("auto","cuda","cpu")][string]$Mode = "auto"
)
$ErrorActionPreference = "Stop"
$Root = (Resolve-Path (Join-Path $PSScriptRoot "../..")).Path
$Venv = Join-Path $Root ".venv-triposr"
if (-not (Get-Command python -ErrorAction SilentlyContinue)) { throw "Install Python 3.8+ first." }
python -c "import sys; assert sys.version_info >= (3,8), 'Python 3.8+ required'"
python -m venv $Venv
$Py = Join-Path $Venv "Scripts/python.exe"
& $Py -m pip install --upgrade pip setuptools wheel
if ($Mode -eq "auto") {
  if (Get-Command nvidia-smi -ErrorAction SilentlyContinue) { $Mode = "cuda" } else { $Mode = "cpu" }
}
if ($Mode -eq "cuda") {
  & $Py -m pip install torch torchvision torchaudio --index-url https://download.pytorch.org/whl/cu121
} else {
  & $Py -m pip install torch torchvision torchaudio --index-url https://download.pytorch.org/whl/cpu
}
bash (Join-Path $Root "tools/3d/setup_triposr.sh")
& $Py -m pip install -r (Join-Path $Root ".tools/TripoSR/requirements.txt")
& $Py -m pip install Pillow
& $Py -c "import torch; print('PyTorch:',torch.__version__); print('CUDA:',torch.cuda.is_available())"
Write-Host "Environment ready. Activate with: .venv-triposr\Scripts\Activate.ps1"
