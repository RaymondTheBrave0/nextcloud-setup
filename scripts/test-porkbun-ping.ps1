# Test Porkbun API authentication with ping endpoint
$apiKey       = $env:PORKBUN_API_KEY
$secretApiKey = $env:PORKBUN_SECRET_KEY

if (-not $apiKey -or -not $secretApiKey) {
    Write-Error "Porkbun API credentials are missing from environment variables."
    exit 1
}

# Test with ping endpoint
$pingEndpoint = "https://porkbun.com/api/json/v3/ping"

$headers = @{
    "Content-Type" = "application/json"
}

$body = @{
    "apikey" = $apiKey
    "secretapikey" = $secretApiKey
} | ConvertTo-Json

Write-Host "Testing Porkbun API authentication..."
Write-Host "Endpoint: $pingEndpoint"

try {
    $response = Invoke-RestMethod -Method POST -Uri $pingEndpoint -Body $body -Headers $headers -ErrorAction Stop
    Write-Host "API Response:"
    Write-Host ($response | ConvertTo-Json)
    
    if ($response.status -eq "SUCCESS") {
        Write-Host "`nAPI authentication successful!"
        Write-Host "Your IP: $($response.yourIp)"
    } else {
        Write-Host "`nAPI authentication failed!"
        Write-Host "Status: $($response.status)"
        Write-Host "Message: $($response.message)"
    }
} catch {
    Write-Error "Failed to connect to API: $_"
    
    # Try to get more details about the error
    if ($_.Exception.Response) {
        $reader = New-Object System.IO.StreamReader($_.Exception.Response.GetResponseStream())
        $responseBody = $reader.ReadToEnd()
        Write-Host "Response body: $responseBody"
    }
}
