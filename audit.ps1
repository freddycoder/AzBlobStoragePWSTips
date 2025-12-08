# Download the windows-security-audit from the azure storage account and execute it
# Publish the result to azure storage table

param(
    $storageAccountName = "",
    $containerName = "",
    $accessKey = ""
)

$ErrorActionPreference = "Stop"

# First verify if the Azure module is installed
if (-not (Get-Module -ListAvailable -Name Az.Storage)) {
    Write-Host "Az.Storage module not found. Installing..."
    Install-Module -Name Az.Storage -Scope CurrentUser -Force -Verbose
} else {
    Write-Host "Az.Storage module is already installed."
}

# Import the module
Import-Module Az.Storage -Verbose

# Get an existing storage account context
Write-Host "Getting storage account context for '$storageAccountName'..."
$context = New-AzStorageContext `
    -StorageAccountName $storageAccountName `
    -StorageAccountKey $accessKey

# Download the audit script from the storage account
New-Item -ItemType Directory -Path ".\temp" -ErrorAction SilentlyContinue | Out-Null
$scriptBlobName = "scripts\windows-security-audit-1.ps1"
$localScriptPath = ".\temp\windows-security-audit-1.ps1"
Write-Host "Downloading audit script '$scriptBlobName' from container '$containerName'..."
Get-AzStorageBlobContent -Container $containerName -Blob $scriptBlobName -Destination $localScriptPath -Context $context -Force

Write-Host "Executing the audit script..."
# Execute the downloaded audit script
& $localScriptPath

# Upload the audit results to the storage account table devaudit
$auditResultsBlobName = "audits\audit_results.json"
$localAuditResultsPath = ".\audit_results.json"
Write-Host "Uploading audit results '$localAuditResultsPath' to container '$containerName'..."
Set-AzStorageBlobContent -Container $containerName -File $localAuditResultsPath -Blob $auditResultsBlobName -Context $context -Force

Write-Host "Audit script execution completed."
Write-Host "Uploading audit results to storage account..."

