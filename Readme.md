# Az Storage PowerShell Tips

This repository contains a collection of useful PowerShell tips and scripts for managing Azure Storage resources. Whether you're a beginner or an experienced user, these tips can help you streamline your workflows and improve your productivity when working with Azure Storage.

## Table of Contents

- [Az Storage PowerShell Tips](#az-storage-powershell-tips)
  - [Table of Contents](#table-of-contents)
  - [Getting Started](#getting-started)
  - [Common Tasks](#common-tasks)
  - [Contributing](#contributing)
  - [License](#license)

## Getting Started

To get started with Azure Storage PowerShell, you'll need to have the Azure PowerShell module installed. You can install it using the following command:

```powershell
Install-Module -Name Az -AllowClobber -Scope CurrentUser
```

## Common Tasks

Getting a context for your storage account:

```powershell
$context = New-AzStorageContext `
    -StorageAccountName "your_storage_account_name" `
    -StorageAccountKey "your_storage_account_key"
```

Here are some common tasks you can perform with Azure Storage PowerShell:

- **Upload a File to Blob Storage:**

  ```powershell
    Set-AzStorageBlobContent -File "C:\path\to\your\file.txt" -Container "mycontainer" -Blob "file.txt" -Context $context
  ```

- **Download a File from Blob Storage:**

  ```powershell
    Get-AzStorageBlobContent -Container "mycontainer" -Blob "file.txt" -Destination "C:\path\to\download\file.txt" -Context $context
  ```

## Contributing

Contributions are welcome! If you have a tip or script that you'd like to share, please feel free to submit a pull request. Make sure to include a clear description of what your tip does and any necessary instructions for use.

## License

This repository is licensed under the MIT License. See the [LICENSE](LICENSE) file for more details.