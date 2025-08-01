# Update DNS Records with Porkbun API
# This PowerShell script updates DNS A records at Porkbun using the API

# Load API credentials
$apiKey = "<your_api_key>"
$secretApiKey = "<your_secret_api_key>"

# Define function to update DNS record
function Update-PorkbunDNS {
    param (
        [string]$domain,
        [string]$type,
        [string]$name,
        [string]$content
    )

    $apiEndpoint = "https://porkbun.com/api/json/v3/dns/edit/$domain"
    
    $headers = @{
        "Content-Type" = "application/json"
    }

    $body = @{
        "apikey" = $apiKey
        "secretapikey" = $secretApiKey
        "name" = $name
        "type" = $type
        "content" = $content
        "ttl" = "600"
    } | ConvertTo-Json

    $response = Invoke-RestMethod -Method POST -Uri $apiEndpoint -Body $body -Headers $headers -ErrorAction Stop
    return $response
}

# Get current public IP
$currentIP = (Invoke-RestMethod -Uri "https://api.ipify.org").Trim()

# Update rtbsoftware.org root A record
$responseRoot = Update-PorkbunDNS -domain "rtbsoftware.org" -type "A" -name "@" -content $currentIP
Write-Host "Updated rtbsoftware.org: $($responseRoot.status)"

# Update nextcloud.rtbsoftware.org A record
$responseNextcloud = Update-PorkbunDNS -domain "rtbsoftware.org" -type "A" -name "nextcloud" -content $currentIP
Write-Host "Updated nextcloud.rtbsoftware.org: $($responseNextcloud.status)"

Write-Host "DNS records updated successfully."
