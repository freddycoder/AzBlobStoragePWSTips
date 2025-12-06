# This is a demo script that show cases basic PowerShell functionalities presentent in Readme.md

param(
    $storageAccountName = "",
    $containerName = "",
    $accessKey = ""
)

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

# List all containers in the storage account
Write-Host "Listing all containers in storage account '$storageAccountName':"
Get-AzStorageContainer -Context $context | ForEach-Object {
    Write-Host $_.Name
}

# Upload a sample file to the container
$sampleFilePath = ".\Readme.md"
Write-Host "Uploading file '$sampleFilePath' to container '$containerName'..."
Set-AzStorageBlobContent -File $sampleFilePath -Container $containerName -Context $context -Force

Write-Host "File '$sampleFilePath' uploaded successfully to container '$containerName'."

# List blobs in the container
Write-Host "Listing blobs in container '$containerName':"
Get-AzStorageBlob -Container $containerName -Context $context | ForEach-Object {
    Write-Host $_.Name
}

# Download the uploaded file
$downloadPath = ".\Downloaded_Readme.md"
Write-Host "Downloading blob 'Readme.md' from container '$containerName' to '$downloadPath'..."
Get-AzStorageBlobContent -Container $containerName -Blob "Readme.md" -Destination $downloadPath -Context $context -Force

Write-Host "Blob 'Readme.md' downloaded successfully to '$downloadPath'."

Write-Host "Demo script completed successfully."