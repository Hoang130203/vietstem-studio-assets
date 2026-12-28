# Downloads VieNeu-TTS v3 Turbo model assets from Hugging Face into %LOCALAPPDATA%\VietSTEMStudio\tts\models\
param(
    [string]$TargetDir = (Join-Path $env:LOCALAPPDATA "VietSTEMStudio\tts\models\vieneu-v3-turbo"),
    [string]$ModelRepo = "pnnbao-ump/VieNeu-TTS-v3-Turbo",
    [string]$CodecRepo = "OpenMOSS-Team/MOSS-Audio-Tokenizer-Nano-ONNX"
)

$ErrorActionPreference = "Stop"
New-Item -ItemType Directory -Force -Path $TargetDir | Out-Null
New-Item -ItemType Directory -Force -Path (Join-Path $TargetDir "codec") | Out-Null

Write-Host "Target directory: $TargetDir" -ForegroundColor Cyan

if (Get-Command hf -ErrorAction SilentlyContinue) {
    Write-Host "Downloading VieNeu-TTS v3 Turbo via hf CLI..."
    hf download $ModelRepo --local-dir $TargetDir
    Write-Host "Downloading MOSS Audio Tokenizer Nano ONNX..."
    hf download $CodecRepo --local-dir (Join-Path $TargetDir "codec")
    Write-Host "Done!" -ForegroundColor Green
    exit 0
}

if (Get-Command huggingface-cli -ErrorAction SilentlyContinue) {
    Write-Host "Downloading VieNeu-TTS v3 Turbo via huggingface-cli..."
    huggingface-cli download $ModelRepo --local-dir $TargetDir
    Write-Host "Downloading MOSS Audio Tokenizer Nano ONNX..."
    huggingface-cli download $CodecRepo --local-dir (Join-Path $TargetDir "codec")
    Write-Host "Done!" -ForegroundColor Green
    exit 0
}

Write-Host "Hugging Face CLI (hf / huggingface-cli) not found." -ForegroundColor Yellow
Write-Host "Install with: pip install -U huggingface_hub"
Write-Host "Or manually download from:"
Write-Host "  - https://huggingface.co/$ModelRepo"
Write-Host "  - https://huggingface.co/$CodecRepo"
exit 1
