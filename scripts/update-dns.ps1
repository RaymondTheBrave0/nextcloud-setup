# Update DNS Records with Porkbun API
# This PowerShell script updates DNS A records at Porkbun using the API

# Load API credentials from environment variables
$apiKey       = $env:PORKBUN_API_KEY
$secretApiKey = $env:PORKBUN_SECRET_KEY

if (-not $apiKey -or -not $secretApiKey) {
    Write-Error "Porkbun API credentials are missing from environment variables."
    exit 1
}

# Define function to update DNS record
function Update-PorkbunDNS {
    param (
        [string]$domain,
        [string]$type,
        [string]$name,
        [string]$content
    )

    $headers = @{
        "Content-Type" = "application/json"
    }

    $authBody = @{
        "apikey" = $apiKey
        "secretapikey" = $secretApiKey
    }

    # First, retrieve existing records to find any conflicting ones
    $retrieveEndpoint = "https://api.porkbun.com/api/json/v3/dns/retrieve/$domain"
    $existingRecords = Invoke-RestMethod -Method POST -Uri $retrieveEndpoint -Body ($authBody | ConvertTo-Json) -Headers $headers -ErrorAction Stop
    
    # Find and delete any conflicting records (ALIAS, CNAME, or existing A records)
    if ($existingRecords.status -eq "SUCCESS") {
        foreach ($record in $existingRecords.records) {
            # Check if this record conflicts with what we're trying to create
            $shouldDelete = $false
            
            if ($name -eq "" -or $name -eq "@") {
                # For root domain
                if ($record.name -eq $domain -and ($record.type -eq "ALIAS" -or $record.type -eq "A")) {
                    $shouldDelete = $true
                }
            } else {
                # For subdomains
                if ($record.name -eq "$name.$domain" -and ($record.type -eq "CNAME" -or $record.type -eq "A")) {
                    $shouldDelete = $true
                }
                # Also check for wildcard CNAME that might conflict
                if ($record.name -eq "*.$domain" -and $record.type -eq "CNAME") {
                    Write-Host "Warning: Wildcard CNAME exists. This might need manual removal."
                }
            }
            
            if ($shouldDelete) {
                Write-Host "Deleting existing $($record.type) record for $($record.name) (ID: $($record.id))..."
                $deleteEndpoint = "https://api.porkbun.com/api/json/v3/dns/delete/$domain/$($record.id)"
                
                try {
                    $deleteResponse = Invoke-RestMethod -Method POST -Uri $deleteEndpoint -Body ($authBody | ConvertTo-Json) -Headers $headers -ErrorAction Stop
                    if ($deleteResponse.status -eq "SUCCESS") {
                        Write-Host "Deleted successfully."
                    } else {
                        Write-Host "Delete failed: $($deleteResponse.message)"
                    }
                } catch {
                    Write-Host "Failed to delete: $_"
                }
            }
        }
    }

    # Now create the new A record
    $createEndpoint = "https://api.porkbun.com/api/json/v3/dns/create/$domain"
    $createBody = @{
        "apikey" = $apiKey
        "secretapikey" = $secretApiKey
        "name" = $name
        "type" = $type
        "content" = $content
        "ttl" = "600"
    } | ConvertTo-Json

    try {
        $response = Invoke-RestMethod -Method POST -Uri $createEndpoint -Body $createBody -Headers $headers -ErrorAction Stop
        return $response
    } catch {
        Write-Error "Failed to create DNS record: $_"
        throw
    }
}

# Get current public IP
$currentIP = (Invoke-RestMethod -Uri "https://api.ipify.org").Trim()
Write-Host "Current public IP: $currentIP"
Write-Host ""

# Update rtbsoftware.org root A record
Write-Host "Updating rtbsoftware.org A record..."
$responseRoot = Update-PorkbunDNS -domain "rtbsoftware.org" -type "A" -name "" -content $currentIP
Write-Host "Status: $($responseRoot.status)"
Write-Host ""

# Update nextcloud.rtbsoftware.org A record
Write-Host "Updating nextcloud.rtbsoftware.org A record..."
$responseNextcloud = Update-PorkbunDNS -domain "rtbsoftware.org" -type "A" -name "nextcloud" -content $currentIP
Write-Host "Status: $($responseNextcloud.status)"
Write-Host ""

Write-Host "DNS records updated successfully."
