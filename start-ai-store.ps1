# Starts ngrok + n8n so the AI Store Telegram bot can receive messages.
# Usage:  .\start-ai-store.ps1
#    or:  .\start-ai-store.ps1 -Domain your-name.ngrok-free.app   (free fixed address from dashboard.ngrok.com/domains)
param([string]$Domain = "")

# Stop old ngrok tunnels
Get-Process ngrok -ErrorAction SilentlyContinue | Stop-Process -Force

$ngArgs = if ($Domain) { "http --url=$Domain 5678" } else { "http 5678" }
Start-Process ngrok -ArgumentList $ngArgs -WindowStyle Hidden | Out-Null

$url = $null
for ($i = 0; $i -lt 20 -and -not $url; $i++) {
    Start-Sleep -Seconds 1
    try { $url = (Invoke-RestMethod http://127.0.0.1:4040/api/tunnels).tunnels[0].public_url } catch {}
}
if (-not $url) { Write-Host "ngrok did not start. Run 'ngrok http 5678' to see the error." -ForegroundColor Red; exit 1 }

$env:WEBHOOK_URL = "$url/"
$env:N8N_WEBHOOK_URL = "$url/"
Write-Host ""
Write-Host "Public address: $url" -ForegroundColor Green
Write-Host "n8n editor:     http://localhost:5678" -ForegroundColor Green
Write-Host "Keep this window open while the bot should work. Ctrl+C stops n8n." -ForegroundColor Yellow
Write-Host ""
n8n start
