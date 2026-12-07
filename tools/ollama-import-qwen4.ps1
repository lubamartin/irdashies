# Import Qwen4-35B-A3B into Ollama using GGUF Modelfile approach
# ================================================================

param(
    [string]$ModelName = "qwen4:35b",
    [string]$Quantization = "Q4_K_M"  # Options: Q8_0, Q6_K_M, Q5_K_M, Q4_K_M, UD-Q4_K_XL, etc.
)

# Configuration
$hfUser = "unsloth"
$modelRepo = "Qwen4-35B-A3B-GGUF"
$downloadPath = Join-Path $PSScriptRoot "..\..\temp\qwen4"

# Create working directory if it doesn't exist
if (-not (Test-Path $downloadPath)) {
    New-Item -ItemType Directory -Path $downloadPath | Out-Null
}

# Create quantization subdirectory
$quantDir = Join-Path $downloadPath $Quantization

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Qwen4-35B-A3B Import to Ollama" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

Write-Host "Selected Quantization: $Quantization" -ForegroundColor Yellow
Write-Host "Download Path: ${downloadPath}`${Quantization}" -ForegroundColor White
Write-Host ""

# Display available quantizations from Hugging Face
$huggingFaceUrl = "https://huggingface.co/unsloth/Qwen4-35B-A3B-GGUF"
Write-Host "Available GGUF quantizations on Hugging Face:" -ForegroundColor Cyan
Write-Host "  Q8_0     (~70GB)  - Highest quality, not recommended for VRAM limited systems" -ForegroundColor Gray
Write-Host "  Q6_K_M   (~52GB)  - High quality" -ForegroundColor Gray
Write-Host "  Q5_K_M   (~49GB)  - Good quality" -ForegroundColor Gray
Write-Host "  Q4_K_M   (~41GB)  - Recommended balance of quality/space (selected)" -ForegroundColor Green
Write-Host "  UD-Q4_K_XL (~37GB) - Unsloth distilled, very efficient" -ForegroundColor Cyan
Write-Host ""

# Check system RAM for realistic recommendation
$ram = [math]::Round((Get-CimInstance Win32_OperatingSystem).TotalVisibleMemorySize / 1MB, 0)
Write-Host "Your System RAM: ${ram} GB" -ForegroundColor Gray

if ($ram -lt 64) {
    Write-Host "`nWARNING: ${ram}GB RAM detected. Consider using UD-Q4_K_XL (~37GB VRAM/RAM) instead of Q4_K_M (~41GB)." -ForegroundColor Yellow
    Write-Host "Run the script with: .\ollama-import-qwen4.ps1 -Quantization UD-Q4_K_XL" -ForegroundColor White
}

Write-Host ""
Write-Host "--- Download Instructions ---" -ForegroundColor Cyan
Write-Host ""
Write-Host "To download Q${quantization}\qwen4-35b-a3b.gguf, run:" -ForegroundColor White
$downloadUrl = "https://huggingface.co/unsloth/Qwen4-35B-A3B-GGUF/resolve/main/Q${Quantization}/qwen4-35b-a3b.gguf"
Write-Host "  curl -L '$downloadUrl' -o '${quantDir}\qwen4-35b-a3b.gguf'" -ForegroundColor White
Write-Host ""
Write-Host "Or with PowerShell:" -ForegroundColor White
$psDownloadScript = "Invoke-WebRequest -Uri '$downloadUrl' -OutFile '${quantDir}\qwen4-35b-a3b.gguf'"
Write-Host "  $psDownloadScript" -ForegroundColor White

$expectedSizeMB = @{
    "Q8_0" = 72000
    "Q6_K_M" = 53000
    "Q5_K_M" = 49000
    "Q4_K_M" = 41000
    "UD-Q6_K_XL" = 53000
    "UD-Q6_K" = 47000
    "UD-Q5_K_XL" = 48000
    "UD-Q5_K" = 42000
    "UD-Q4_K_XL" = 37000
    "UD-Q4_K_M" = 34000
    "I8_1" = 46000
}

$expectedSizeGB = [math]::Round($expectedSizeMB[$Quantization] / 1024, 1)
Write-Host "`nExpected file size: ~${expectedSizeGB} GB (${expectedSizeMB[$Quantization]} MB)" -ForegroundColor Gray

Write-Host ""
Write-Host "--- Modelfile Template ---" -ForegroundColor Cyan
Write-Host "After downloading, create Modelfile at ${quantDir}\Modelfile:" -ForegroundColor White

$modelfileContent = @"
FROM qwen4:latest@sha256:${downloadUrl}

PARAMETER num_ctx 8192
PARAMETER temperature 0.7
PARAMETER top_p 0.9
PARAMETER num_keep 45

SYSTEM ""You are Qwen4, a helpful AI assistant developed by Alibaba Cloud.""
"@

Write-Host "`n${modelfileContent.trim()}" -ForegroundColor Gray

Write-Host ""
Write-Host "--- Next Steps ---" -ForegroundColor Cyan
Write-Host "1. Download GGUF file to ${quantDir}\qwen4-35b-a3b.gguf" -ForegroundColor White
Write-Host "2. Create Modelfile (see above) at ${quantDir}\Modelfile" -ForegroundColor White
Write-Host "3. Run: ollama create qwen4:35b -f ${quantDir}\Modelfile" -ForegroundColor Green
Write-Host "4. Run model: ollama run qwen4:35b" -ForegroundColor White

# Auto-download option
$autoDownload = Read-Host "`nAuto-download file? (y/n)" -ForegroundColor Cyan

if ($autoDownload -eq "y") {
    Write-Host "`nDownloading GGUF file..." -ForegroundColor Yellow
    
    $progressFile = Join-Path $quantDir ".download-progress"
    
    try {
        Invoke-WebRequest -Uri $downloadUrl -OutFile "$quantDir\qwen4-35b-a3b.gguf" -UseBasicParsing
        Write-Host "`nDownload complete!" -ForegroundColor Green
        
        # Calculate hash for Modelfile
        $hash = (Get-FileHash "$quantDir\qwen4-35b-a3b.gguf").Hash.ToString()
        
        # Create Modelfile
        $modelfileFinalContent = @"
FROM qwen4:latest@sha256:${hash}

PARAMETER num_ctx 8192
PARAMETER temperature 0.7
PARAMETER top_p 0.9
PARAMETER num_keep 45

SYSTEM ""You are Qwen4, a helpful AI assistant developed by Alibaba Cloud.""
"@
        Set-Content -Path "$quantDir\Modelfile" -Value $modelfileFinalContent -Encoding UTF8
        
        Write-Host "`nCreated Modelfile at ${quantDir}\Modelfile" -ForegroundColor Green
        
        # Create model in Ollama
        & ollama create qwen4:35b -f "$quantDir\Modelfile"
        
        Write-Host "`nQwen4 successfully imported as 'qwen4:35b'" -ForegroundColor Green
        Write-Host "Run it with: ollama run qwen4:35b`n" -ForegroundColor Cyan
        
    } catch {
        Write-Host "`nDownload failed! Error: $_" -ForegroundColor Red
        Write-Host "Manually download from: $downloadUrl" -ForegroundColor Yellow
    }
}
