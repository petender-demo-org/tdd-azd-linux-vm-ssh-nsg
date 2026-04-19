targetScope = 'resourceGroup'

@description('Azure region for all resources')
param location string = 'eastus2'

@description('Environment name used in resource naming (e.g., demo, dev)')
@minLength(1)
@maxLength(10)
param environment string

@description('Project name for tagging')
param projectName string = 'linux-vm-ssh-nsg'

@secure()
@description('VM admin password. Set via: azd env set VM_ADMIN_PASSWORD <value>')
param vmAdminPassword string

@description('VM admin username')
param vmAdminUsername string = 'azureadmin'

var uniqueSuffix = uniqueString(resourceGroup().id)

var tags = {
  Environment: environment
  ManagedBy: 'Bicep'
  Project: projectName
  SecurityControl: 'Ignore'
}

var logAnalyticsName = 'log-linuxvm-${environment}'
var vnetName = 'vnet-linuxvm-${environment}'
var subnetName = 'snet-workload-${environment}'
var nsgName = 'nsg-workload-${environment}'
var pipName = 'pip-vm-linux-${environment}'
var nicName = 'nic-vm-linux-${environment}'
var vmName = take('vm-linux-${uniqueSuffix}', 15)

// Phase 1: Monitoring
module monitoring 'modules/monitoring.bicep' = {
  name: 'monitoring-deploy'
  params: {
    logAnalyticsName: logAnalyticsName
    location: location
    tags: tags
  }
}

// Phase 2: Networking
module networking 'modules/networking.bicep' = {
  name: 'networking-deploy'
  params: {
    vnetName: vnetName
    nsgName: nsgName
    pipName: pipName
    subnetName: subnetName
    location: location
    tags: tags
    logAnalyticsWorkspaceId: monitoring.outputs.workspaceResourceId
  }
}

// Phase 3: Compute
module virtualMachine 'modules/virtual-machine.bicep' = {
  name: 'virtual-machine-deploy'
  params: {
    vmName: vmName
    nicName: nicName
    location: location
    tags: tags
    subnetId: networking.outputs.subnetId
    pipResourceId: networking.outputs.pipResourceId
    adminPassword: vmAdminPassword
    adminUsername: vmAdminUsername
  }
}

// Outputs
@description('Resource group name')
output resourceGroupName string = resourceGroup().name

@description('VM name')
output vmName string = virtualMachine.outputs.vmName

@description('Public IP address name — use `az network public-ip show` to get the actual IP')
output publicIpName string = networking.outputs.pipName

@description('SSH connection command hint')
output sshCommand string = 'ssh ${vmAdminUsername}@<public-ip>'

@description('Log Analytics workspace name')
output logAnalyticsName string = monitoring.outputs.workspaceName
