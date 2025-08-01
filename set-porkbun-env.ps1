# Set Porkbun API Environment Variables
# Replace the placeholder values with your actual API keys

# TEMPORARY (current session only)
$env:PORKBUN_API_KEY = "pk1_43abb9b41fe32c40a06c1849f232fc4c0dda57e26b55db4df761271a5ae414b1"
$env:PORKBUN_SECRET_KEY = "sk1_6dd5850ebc0ab70578a9918b52a605bb89e0222f6d6c2db8e4021b839f75aea2"

# PERSISTENT (saved to user profile)
[Environment]::SetEnvironmentVariable("PORKBUN_API_KEY", "pk1_43abb9b41fe32c40a06c1849f232fc4c0dda57e26b55db4df761271a5ae414b1", "User")
[Environment]::SetEnvironmentVariable("PORKBUN_SECRET_KEY", "sk1_6dd5850ebc0ab70578a9918b52a605bb89e0222f6d6c2db8e4021b839f75aea2", "User")

Write-Host "Environment variables set successfully!" -ForegroundColor Green
Write-Host "Please close and re-open PowerShell to ensure the persistent variables are loaded."
