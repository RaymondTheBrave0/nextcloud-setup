# Test Porkbun API connection
$apiKey       = $env:PORKBUN_API_KEY
$secretApiKey = $env:PORKBUN_SECRET_KEY

if (-not $apiKey -or -not $secretApiKey) {
    Write-Error "Porkbun API credentials are missing from environment variables."
    exit 1
}

# Test retrieving DNS records
$domain = "rtbsoftware.org"
$endpoint = "https://porkbun.com/api/json/v3/dns/retrieve/$domain"

$headers = @{
    "Content-Type" = "application/json"
}

$body = @{
    "apikey" = $apiKey
    "secretapikey" = $secretApiKey
} | ConvertTo-Json

Write-Host "Testing API connection to Porkbun..."
Write-Host "Endpoint: $endpoint"

try {
    $response = Invoke-RestMethod -Method POST -Uri $endpoint -Body $body -Headers $headers -ErrorAction Stop
    Write-Host "API connection successful!"
    Write-Host "Current DNS records for ${domain}:"
    $response.records | ForEach-Object {
        Write-Host "  - $($_.name) : $($_.type) : $($_.content)"
    }
} catch {
    Write-Error "Failed to connect to API: $_"
    Write-Host "Response: $($_.Exception.Response)"
}
