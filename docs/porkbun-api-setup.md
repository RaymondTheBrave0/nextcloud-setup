# Porkbun API Setup Guide

## Getting Your API Keys

Follow these steps to obtain your Porkbun API credentials:

### Step 1: Log into Porkbun
1. Go to https://porkbun.com
2. Click "Sign In" in the top right
3. Enter your username and password

### Step 2: Enable API Access for Your Domain
1. Once logged in, go to "Domain Management"
2. Find `rtbsoftware.org` in your domain list
3. Click on the domain name
4. Look for "API Access" or "Details" section
5. Toggle "API Access" to ON for this domain

### Step 3: Generate API Keys
1. Go to Account Settings (click your username in top right)
2. Navigate to "API" or "API Keys" section
3. Click "Create API Key" or "Generate New API Key"
4. You'll receive:
   - **API Key**: A string like `pk1_abcdef123456...`
   - **Secret API Key**: A longer string like `sk1_xyz789...`

### Step 4: Save Your Keys Securely
**IMPORTANT**: 
- Copy both keys immediately - the Secret API Key is only shown once!
- Never commit these keys to Git
- Store them in a secure password manager

### Step 5: Update the Script
1. Edit `scripts\update-dns.ps1`
2. Replace `<your_api_key>` with your actual API key
3. Replace `<your_secret_api_key>` with your actual secret API key

## Alternative: Use Environment Variables (Recommended)

Instead of hardcoding API keys in the script, use environment variables:

### Setting Environment Variables in Windows:
```powershell
# Set environment variables for current session
$env:PORKBUN_API_KEY = "your_actual_api_key"
$env:PORKBUN_SECRET_KEY = "your_actual_secret_key"

# Or set them permanently (requires admin privileges)
[Environment]::SetEnvironmentVariable("PORKBUN_API_KEY", "your_actual_api_key", "User")
[Environment]::SetEnvironmentVariable("PORKBUN_SECRET_KEY", "your_actual_secret_key", "User")
```

### Updated Script with Environment Variables:
```powershell
# In update-dns.ps1, replace the hardcoded keys with:
$apiKey = $env:PORKBUN_API_KEY
$secretApiKey = $env:PORKBUN_SECRET_KEY

if (-not $apiKey -or -not $secretApiKey) {
    Write-Host "Error: Porkbun API credentials not found in environment variables" -ForegroundColor Red
    exit 1
}
```

## Testing Your API Keys

Once you have your keys, test them:

```powershell
# Quick test to verify API access
$testBody = @{
    "apikey" = "your_api_key"
    "secretapikey" = "your_secret_key"
} | ConvertTo-Json

$response = Invoke-RestMethod -Method POST -Uri "https://porkbun.com/api/json/v3/ping" -Body $testBody -ContentType "application/json"
Write-Host "API Test: $($response.status)"
```

## Security Best Practices

1. **Never share your API keys**
2. **Never commit keys to version control**
3. **Use environment variables or secure vaults**
4. **Rotate keys periodically**
5. **Limit API access to only necessary domains**

## Troubleshooting

- If API access is grayed out, contact Porkbun support
- Some new accounts may need to wait 24-48 hours for API access
- Ensure your account is verified and in good standing
