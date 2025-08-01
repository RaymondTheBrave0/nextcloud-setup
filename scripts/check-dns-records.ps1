# Check current DNS records at Porkbun
$apiKey       = $env:PORKBUN_API_KEY
$secretApiKey = $env:PORKBUN_SECRET_KEY

if (-not $apiKey -or -not $secretApiKey) {
    Write-Error "Porkbun API credentials are missing from environment variables."
    exit 1
}

$domain = "rtbsoftware.org"
$endpoint = "https://api.porkbun.com/api/json/v3/dns/retrieve/$domain"

$headers = @{
    "Content-Type" = "application/json"
}

$body = @{
    "apikey" = $apiKey
    "secretapikey" = $secretApiKey
} | ConvertTo-Json

Write-Host "Retrieving DNS records for $domain..."
Write-Host ""

try {
    $response = Invoke-RestMethod -Method POST -Uri $endpoint -Body $body -Headers $headers -ErrorAction Stop
    
    if ($response.status -eq "SUCCESS") {
        Write-Host "Current DNS records:"
        Write-Host ""
        
        $response.records | ForEach-Object {
            Write-Host "Name: $($_.name)"
            Write-Host "Type: $($_.type)"
            Write-Host "Content: $($_.content)"
            Write-Host "TTL: $($_.ttl)"
            Write-Host "ID: $($_.id)"
            Write-Host "---"
        }
    } else {
        Write-Error "Failed to retrieve records: $($response.message)"
    }
} catch {
    Write-Error "Failed to connect to API: $_"
}
