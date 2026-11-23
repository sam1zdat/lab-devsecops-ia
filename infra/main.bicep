// =============================================================================
// Lab DevSecOps x IA — VM de travail (lots 0 a 4)
// Portee : groupe de ressources dedie. Abonnement personnel uniquement.
// Principes : aucun port ouvert hors SSH depuis une seule IP, aucune identite
// Azure sur la VM (les agents ne peuvent rien faire dans Azure), arret
// automatique chaque soir, alerte de budget.
// =============================================================================

targetScope = 'resourceGroup'

@description('Region Azure. France Central par defaut.')
param location string = 'francecentral'

@description('Prefixe des noms de ressources.')
@minLength(3)
@maxLength(12)
param prefix string = 'labsec'

@description('Nom de l utilisateur administrateur de la VM.')
param adminUsername string = 'labadmin'

@description('Cle publique SSH (ed25519 recommandee). Pas de mot de passe.')
param sshPublicKey string

@description('Votre adresse IPv4 publique. Seule source autorisee en SSH.')
param allowedSshSourceIp string

@description('Taille de la VM. D4as_v5 = 4 vCPU, 16 Go de RAM.')
param vmSize string = 'Standard_D4as_v5'

@description('Taille du disque systeme, en Go.')
@minValue(64)
@maxValue(512)
param osDiskSizeGB int = 128

@description('Image Ubuntu : offre (verifiee par le script de deploiement).')
param imageOffer string = 'ubuntu-24_04-lts'

@description('Image Ubuntu : SKU (Gen2, requis pour Trusted Launch).')
param imageSku string = 'server'

@description('Heure d arret automatique quotidien (HHmm).')
param autoShutdownTime string = '2100'

@description('Fuseau horaire de l arret automatique (format Windows).')
param autoShutdownTimeZone string = 'Romance Standard Time'

@description('Adresse e-mail pour l arret automatique et les alertes de budget.')
param notificationEmail string

@description('Budget mensuel en devise de l abonnement. Alerte seulement, pas un plafond.')
@minValue(5)
param monthlyBudget int = 30

@description('Creer l alerte de budget (a desactiver lors d un redeploiement un autre mois).')
param deployBudget bool = true

@description('Premier jour du mois courant, pour le budget.')
param budgetStartDate string = '${utcNow('yyyy-MM')}-01'

var vmName = '${prefix}-vm'
var cloudInit = replace(loadTextContent('cloud-init.yaml'), '__ADMIN_USER__', adminUsername)
var tags = {
  projet: 'lab-devsecops-ia'
  usage: 'lab-vulnerable-isole'
  proprietaire: 'perso'
}

// --- Reseau ------------------------------------------------------------------

resource nsg 'Microsoft.Network/networkSecurityGroups@2024-05-01' = {
  name: '${prefix}-nsg'
  location: location
  tags: tags
  properties: {
    securityRules: [
      {
        name: 'Autoriser-SSH-depuis-IP-admin'
        properties: {
          priority: 100
          direction: 'Inbound'
          access: 'Allow'
          protocol: 'Tcp'
          sourceAddressPrefix: '${allowedSshSourceIp}/32'
          sourcePortRange: '*'
          destinationAddressPrefix: '*'
          destinationPortRange: '22'
        }
      }
      {
        name: 'Refuser-tout-le-reste-en-entree'
        properties: {
          priority: 4096
          direction: 'Inbound'
          access: 'Deny'
          protocol: '*'
          sourceAddressPrefix: '*'
          sourcePortRange: '*'
          destinationAddressPrefix: '*'
          destinationPortRange: '*'
        }
      }
    ]
  }
}

resource vnet 'Microsoft.Network/virtualNetworks@2024-05-01' = {
  name: '${prefix}-vnet'
  location: location
  tags: tags
  properties: {
    addressSpace: {
      addressPrefixes: [
        '10.42.0.0/16'
      ]
    }
    subnets: [
      {
        name: 'lab'
        properties: {
          addressPrefix: '10.42.1.0/24'
          networkSecurityGroup: {
            id: nsg.id
          }
        }
      }
    ]
  }
}

resource pip 'Microsoft.Network/publicIPAddresses@2024-05-01' = {
  name: '${prefix}-pip'
  location: location
  tags: tags
  sku: {
    name: 'Standard'
  }
  properties: {
    publicIPAllocationMethod: 'Static'
    publicIPAddressVersion: 'IPv4'
  }
}

resource nic 'Microsoft.Network/networkInterfaces@2024-05-01' = {
  name: '${prefix}-nic'
  location: location
  tags: tags
  properties: {
    ipConfigurations: [
      {
        name: 'ipconfig1'
        properties: {
          privateIPAllocationMethod: 'Dynamic'
          subnet: {
            id: vnet.properties.subnets[0].id
          }
          publicIPAddress: {
            id: pip.id
          }
        }
      }
    ]
  }
}

// --- Machine virtuelle -------------------------------------------------------
// Pas d identite managee : la VM n a aucun droit dans Azure.

resource vm 'Microsoft.Compute/virtualMachines@2024-07-01' = {
  name: vmName
  location: location
  tags: tags
  properties: {
    hardwareProfile: {
      vmSize: vmSize
    }
    storageProfile: {
      imageReference: {
        publisher: 'Canonical'
        offer: imageOffer
        sku: imageSku
        version: 'latest'
      }
      osDisk: {
        name: '${prefix}-osdisk'
        createOption: 'FromImage'
        diskSizeGB: osDiskSizeGB
        deleteOption: 'Delete'
        managedDisk: {
          storageAccountType: 'StandardSSD_LRS'
        }
      }
    }
    osProfile: {
      computerName: vmName
      adminUsername: adminUsername
      customData: base64(cloudInit)
      linuxConfiguration: {
        disablePasswordAuthentication: true
        ssh: {
          publicKeys: [
            {
              path: '/home/${adminUsername}/.ssh/authorized_keys'
              keyData: sshPublicKey
            }
          ]
        }
      }
    }
    securityProfile: {
      securityType: 'TrustedLaunch'
      uefiSettings: {
        secureBootEnabled: true
        vTpmEnabled: true
      }
    }
    networkProfile: {
      networkInterfaces: [
        {
          id: nic.id
          properties: {
            deleteOption: 'Delete'
          }
        }
      ]
    }
    diagnosticsProfile: {
      bootDiagnostics: {
        enabled: true
      }
    }
  }
}

// --- Arret automatique chaque soir -------------------------------------------

resource autoShutdown 'Microsoft.DevTestLab/schedules@2018-09-15' = {
  name: 'shutdown-computevm-${vmName}'
  location: location
  tags: tags
  properties: {
    status: 'Enabled'
    taskType: 'ComputeVmShutdownTask'
    dailyRecurrence: {
      time: autoShutdownTime
    }
    timeZoneId: autoShutdownTimeZone
    targetResourceId: vm.id
    notificationSettings: {
      status: 'Enabled'
      timeInMinutes: 30
      emailRecipient: notificationEmail
    }
  }
}

// --- Alerte de budget (sur le groupe de ressources) --------------------------

resource budget 'Microsoft.Consumption/budgets@2023-05-01' = if (deployBudget) {
  name: '${prefix}-budget'
  properties: {
    category: 'Cost'
    amount: monthlyBudget
    timeGrain: 'Monthly'
    timePeriod: {
      startDate: budgetStartDate
    }
    notifications: {
      reel50: {
        enabled: true
        operator: 'GreaterThan'
        threshold: 50
        thresholdType: 'Actual'
        contactEmails: [
          notificationEmail
        ]
      }
      reel80: {
        enabled: true
        operator: 'GreaterThan'
        threshold: 80
        thresholdType: 'Actual'
        contactEmails: [
          notificationEmail
        ]
      }
      prevision100: {
        enabled: true
        operator: 'GreaterThan'
        threshold: 100
        thresholdType: 'Forecasted'
        contactEmails: [
          notificationEmail
        ]
      }
    }
  }
}

// --- Sorties -----------------------------------------------------------------

output ipPublique string = pip.properties.ipAddress
output commandeSsh string = 'ssh ${adminUsername}@${pip.properties.ipAddress}'
output exempleTunnel string = 'ssh -N -L 8000:127.0.0.1:8000 ${adminUsername}@${pip.properties.ipAddress}'
