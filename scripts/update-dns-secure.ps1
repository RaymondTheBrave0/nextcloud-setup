# Update DNS Records with Porkbun API (Secure Version)
# This script uses environment variables for API credentials

param(
    [switch]$TestOnly = $false,
    [switch]$Verbose = $false
)

# Load API credentials from environment variables
$apiKey = $env:PORKBUN_API_KEY
$secretApiKey = $env:PORKBUN_SECRET_KEY

# Validate credentials
if (-not $apiKey -or -not $secretApiKey) {
    Write-Host "Error: Porkbun API credentials not found in environment variables" -ForegroundColor Red
    Write-Host "Please set PORKBUN_API_KEY and PORKBUN_SECRET_KEY environment variables" -ForegroundColor Yellow
    Write-Host "Example: `$env:PORKBUN_API_KEY = 'your_api_key_here'" -ForegroundColor Gray
    exit 1
}

# Function to get current DNS records
function Get-PorkbunDNS {
    param (
        [string]$domain
    )
    
    $apiEndpoint = "https://porkbun.com/api/json/v3/dns/retrieve/$domain"
    
    $body = @{
        "apikey" = $apiKey
        "secretapikey" = $secretApiKey
    } | ConvertTo-Json
    
    $response = Invoke-RestMethod -Method POST -Uri $apiEndpoint -Body $body -ContentType "application/json" -ErrorAction Stop
    return $response
}

# Function to update DNS record
function Update-PorkbunDNS {
    param (
        [string]$domain,
        [string]$type,
        [string]$name,
        [string]$content,
        [string]$recordId = ""
    )

    # Use edit endpoint if we have a record ID, otherwise use create
    $action = if ($recordId) { "edit/$domain/$recordId" } else { "create/$domain" }
    $apiEndpoint = "https://porkbun.com/api/json/v3/dns/$action"
    
    $body = @{
        "apikey" = $apiKey
        "secretapikey" = $secretApiKey
        "name" = $name
        "type" = $type
        "content" = $content
        "ttl" = "600"
    } | ConvertTo-Json

    $response = Invoke-RestMethod -Method POST -Uri $apiEndpoint -Body $body -ContentType "application/json" -ErrorAction Stop
    return $response
}

# Function to delete DNS record
function Remove-PorkbunDNS {
    param (
        [string]$domain,
        [string]$recordId
    )
    
    $apiEndpoint = "https://porkbun.com/api/json/v3/dns/delete/$domain/$recordId"
    
    $body = @{
        "apikey" = $apiKey
        "secretapikey" = $secretApiKey
    } | ConvertTo-Json
    
    $response = Invoke-RestMethod -Method POST -Uri $apiEndpoint -Body $body -ContentType "application/json" -ErrorAction Stop
    return $response
}

try {
    Write-Host "Porkbun DNS Update Script" -ForegroundColor Cyan
    Write-Host "=========================" -ForegroundColor Cyan
    
    # Get current public IP
    Write-Host "`nGetting current public IP..." -ForegroundColor Yellow
    $currentIP = (Invoke-RestMethod -Uri "https://api.ipify.org" -ErrorAction Stop).Trim()
    Write-Host "Current Public IP: $currentIP" -ForegroundColor Green
    
    # Get current DNS records
    Write-Host "`nFetching current DNS records..." -ForegroundColor Yellow
    $dnsRecords = Get-PorkbunDNS -domain "rtbsoftware.org"
    
    if ($Verbose) {
        Write-Host "Current DNS records:" -ForegroundColor Gray
        $dnsRecords.records | Where-Object {$_.type -eq "A"} | Format-Table -Property name, type, content, id
    }
    
    # Find existing A records
    $rootRecord = $dnsRecords.records | Where-Object {$_.type -eq "A" -and ($_.name -eq "rtbsoftware.org" -or $_.name -eq "")}
    $nextcloudRecord = $dnsRecords.records | Where-Object {$_.type -eq "A" -and $_.name -eq "nextcloud.rtbsoftware.org"}
    
    if ($TestOnly) {
        Write-Host "`n[TEST MODE] Would perform the following actions:" -ForegroundColor Magenta
        
        if ($rootRecord) {
            Write-Host "- Update rtbsoftware.org from $($rootRecord.content) to $currentIP" -ForegroundColor Cyan
        } else {
            Write-Host "- Create new A record for rtbsoftware.org pointing to $currentIP" -ForegroundColor Cyan
        }
        
        if ($nextcloudRecord) {
            Write-Host "- Update nextcloud.rtbsoftware.org from $($nextcloudRecord.content) to $currentIP" -ForegroundColor Cyan
        } else {
            Write-Host "- Create new A record for nextcloud.rtbsoftware.org pointing to $currentIP" -ForegroundColor Cyan
        }
        
        Write-Host "`nNo changes made (test mode)" -ForegroundColor Yellow
        exit 0
    }
    
    # Update root domain
    Write-Host "`nUpdating DNS records..." -ForegroundColor Yellow
    
    if ($rootRecord) {
        if ($rootRecord.content -eq $currentIP) {
            Write-Host "rtbsoftware.org already points to $currentIP - no update needed" -ForegroundColor Green
        } else {
            $response = Update-PorkbunDNS -domain "rtbsoftware.org" -type "A" -name "" -content $currentIP -recordId $rootRecord.id
            Write-Host "Updated rtbsoftware.org: $($response.status)" -ForegroundColor Green
        }
    } else {
        $response = Update-PorkbunDNS -domain "rtbsoftware.org" -type "A" -name "" -content $currentIP
        Write-Host "Created A record for rtbsoftware.org: $($response.status)" -ForegroundColor Green
    }
    
    # Update nextcloud subdomain
    if ($nextcloudRecord) {
        if ($nextcloudRecord.content -eq $currentIP) {
            Write-Host "nextcloud.rtbsoftware.org already points to $currentIP - no update needed" -ForegroundColor Green
        } else {
            $response = Update-PorkbunDNS -domain "rtbsoftware.org" -type "A" -name "nextcloud" -content $currentIP -recordId $nextcloudRecord.id
            Write-Host "Updated nextcloud.rtbsoftware.org: $($response.status)" -ForegroundColor Green
        }
    } else {
        $response = Update-PorkbunDNS -domain "rtbsoftware.org" -type "A" -name "nextcloud" -content $currentIP
        Write-Host "Created A record for nextcloud.rtbsoftware.org: $($response.status)" -ForegroundColor Green
    }
    
    # Save the IP to file
    $currentIP | Out-File -FilePath "$PSScriptRoot\..\last-known-ip.txt" -Encoding UTF8
    
    Write-Host "`nDNS update completed successfully!" -ForegroundColor Green
    Write-Host "DNS propagation may take 5-30 minutes." -ForegroundColor Yellow
    
} catch {
    Write-Host "`nError occurred: $_" -ForegroundColor Red
    Write-Host "Response: $($_.Exception.Response)" -ForegroundColor Red
    exit 1
}
