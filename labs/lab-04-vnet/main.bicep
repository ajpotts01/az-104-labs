targetScope = 'subscription'

param rgLocation string
param rgName string

resource rg 'Microsoft.Resources/resourceGroups@2025-04-01' = {
  name: rgName
  location: rgLocation
}

module network 'network.bicep' = {
  name: 'lab04-network-deploy'
  scope: rg
  params: {
    location: rgLocation
  }
}
