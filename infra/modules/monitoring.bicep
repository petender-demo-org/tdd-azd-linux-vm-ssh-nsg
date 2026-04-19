@description('Log Analytics workspace name')
param logAnalyticsName string

@description('Azure region')
param location string

@description('Resource tags')
param tags object

module logAnalytics 'br/public:avm/res/operational-insights/workspace:0.9.0' = {
  name: '${logAnalyticsName}-deploy'
  params: {
    name: logAnalyticsName
    location: location
    tags: tags
    skuName: 'PerGB2018'
    dataRetention: 30
    dailyQuotaGb: 5
  }
}

@description('Log Analytics workspace resource ID')
output workspaceResourceId string = logAnalytics.outputs.resourceId

@description('Log Analytics workspace name')
output workspaceName string = logAnalytics.outputs.name
