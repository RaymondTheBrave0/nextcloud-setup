# Check Current Public IP Address
# This script checks your current public IP and compares it with DNS records

Write-Host "Checking current public IP address..." -ForegroundColor Cyan

# Get current public IP
try {
    $currentIP = (Invoke-RestMethod -Uri "https://api.ipify.org" -ErrorAction Stop).Trim()
    Write-Host "Current Public IP: $currentIP" -ForegroundColor Green
} catch {
    Write-Host "Error getting public IP: $_" -ForegroundColor Red
    exit 1
}

Write-Host "`nChecking DNS records..." -ForegroundColor Cyan

# Check rtbsoftware.org
try {
    $rootDNS = Resolve-DnsName -Name "rtbsoftware.org" -Type A -ErrorAction Stop | Where-Object {$_.Type -eq "A"}
    Write-Host "rtbsoftware.org points to: $($rootDNS.IPAddress -join ', ')" -ForegroundColor Yellow
} catch {
    Write-Host "Error resolving rtbsoftware.org: $_" -ForegroundColor Red
}

# Check nextcloud.rtbsoftware.org
try {
    $nextcloudDNS = Resolve-DnsName -Name "nextcloud.rtbsoftware.org" -Type A -ErrorAction Stop | Where-Object {$_.Type -eq "A"}
    Write-Host "nextcloud.rtbsoftware.org points to: $($nextcloudDNS.IPAddress -join ', ')" -ForegroundColor Yellow
} catch {
    Write-Host "Error resolving nextcloud.rtbsoftware.org: $_" -ForegroundColor Red
}

# Compare IPs
Write-Host "`nComparison:" -ForegroundColor Cyan
if ($rootDNS.IPAddress -contains $currentIP) {
    Write-Host "✓ rtbsoftware.org is correctly pointed to your current IP" -ForegroundColor Green
} else {
    Write-Host "✗ rtbsoftware.org needs to be updated to $currentIP" -ForegroundColor Red
}

if ($nextcloudDNS.IPAddress -contains $currentIP) {
    Write-Host "✓ nextcloud.rtbsoftware.org is correctly pointed to your current IP" -ForegroundColor Green
} else {
    Write-Host "✗ nextcloud.rtbsoftware.org needs to be updated to $currentIP" -ForegroundColor Red
}

# Save current IP to file for reference
$currentIP | Out-File -FilePath "$PSScriptRoot\..\last-known-ip.txt" -Encoding UTF8
Write-Host "`nCurrent IP saved to last-known-ip.txt" -ForegroundColor Gray
