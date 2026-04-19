using './main.bicep'

param environment = readEnvironmentVariable('AZURE_ENV_NAME', 'demo')
param location = readEnvironmentVariable('AZURE_LOCATION', 'eastus2')
param projectName = 'linux-vm-ssh-nsg'
param vmAdminPassword = readEnvironmentVariable('VM_ADMIN_PASSWORD', '')
param vmAdminUsername = 'azureadmin'
