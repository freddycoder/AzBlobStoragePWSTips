param(
    $storageAccountName = "",
    $containerName = "",
    $accessKey = ""
)

$ErrorActionPreference = "Stop"

# First verify if the Azure module is installed
if (-not (Get-Module -ListAvailable -Name Az.Storage)) {
    Write-Host "Az.Storage module not found. Installing..."
    Install-Module -Name Az.Storage -Scope CurrentUser -Force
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

Write-Host "Enabling static website hosting on storage account '$storageAccountName'..."

Write-Host "Static website hosting enabled successfully."

# Upload index.html to the $web container
Write-Host "Uploading 'index.html' to the '$containerName' container..."
Set-AzStorageBlobContent -File ".\web\index.html" `
    -Container $containerName `
    -Blob "index.html" `
    -Context $context `
    -Properties @{ ContentType = "text/html; charset=utf-8";} `
    -Force

# Upload 404.html to the $web container
Write-Host "Uploading '404.html' to the '$containerName' container..."
Set-AzStorageBlobContent -File ".\web\404.html" `
    -Container $containerName `
    -Blob "404.html" `
    -Context $context `
    -Properties @{ ContentType = "text/html; charset=utf-8";} `
    -Force

Write-Host "'index.html' and '404.html' uploaded successfully to the '$containerName' container."
