# Azure Virtual Network Infrastructure with Terraform

This project provisions a complete Azure infrastructure using Terraform, including a virtual network, subnet, Linux virtual machine, network security group, and public IP address.

## Architecture Diagram

```mermaid
graph TB
    subgraph "Azure Resource Group: sathvik-rg-1"
        subgraph "Virtual Network: sathvik-vnet-1"
            subgraph "Subnet: sathvik-subnet-1"
                NIC["Network Interface<br/>sathvik-nic<br/>10.0.0.0/24"]
                VM["Linux VM<br/>sathvik-vm-1<br/>Ubuntu 22.04 LTS<br/>Standard_B2ats_v2"]
                NIC --> VM
            end
        end
        
        NSG["Network Security Group<br/>sathvik-nsg<br/>Allow SSH 22"]
        PIP["Public IP Address<br/>sathvik-public-ip<br/>Static"]
        
        NSG -->|Associated| Subnet["Subnet"]
        PIP -->|Assigned to| NIC
    end
    
    Internet["Internet"]
    Internet -->|SSH Port 22| PIP
```

## Project Overview

This Terraform configuration deploys the following Azure resources:

- **Resource Group**: Central container for all resources
- **Virtual Network**: Address space 10.0.0.0/16
- **Subnet**: Address range 10.0.0.0/24
- **Network Interface**: Connected to subnet with public IP
- **Linux Virtual Machine**: Ubuntu 22.04 LTS with SSH access
- **Network Security Group**: Controls inbound/outbound traffic
- **Public IP Address**: Static IP for VM access

## Prerequisites

### Required Software
- Terraform >= 1.0
- Azure CLI 2.0+
- Azure Subscription

### Azure Setup
1. Install and authenticate Azure CLI:
   ```bash
   az login
   ```
2. Verify your subscription:
   ```bash
   az account list --output table
   ```

### Terraform Installation
- Download from [terraform.io](https://www.terraform.io/downloads.html)
- Add to your system PATH

## Infrastructure Components

### 1. Resource Group
- **Name**: sathvik-rg-1
- **Location**: Central India
- **Purpose**: Container for all Azure resources

### 2. Virtual Network (VNet)
- **Name**: sathvik-vnet-1
- **Address Space**: 10.0.0.0/16
- **Purpose**: Isolated network environment

### 3. Subnet
- **Name**: sathvik-subnet-1
- **Address Range**: 10.0.0.0/24
- **Purpose**: Segmentation within VNet

### 4. Network Interface (NIC)
- **Name**: sathvik-nic
- **IP Configuration**: Dynamic private IP + static public IP
- **Purpose**: Connects VM to subnet

### 5. Linux Virtual Machine
- **Name**: sathvik-vm-1
- **Image**: Ubuntu 22.04 LTS (Canonical)
- **Size**: Standard_B2ats_v2
- **Admin User**: sathvik
- **Authentication**: Password-based
- **OS Disk**: Premium_LRS (Premium SSD)
- **Storage**: 64GB

### 6. Network Security Group (NSG)
- **Name**: sathvik-nsg
- **Rules**:
  - **Inbound SSH**: Port 22, Allow from any source
  - Associated with subnet

### 7. Public IP Address
- **Name**: sathvik-public-ip
- **Allocation**: Static
- **SKU**: Standard
- **Purpose**: Public internet access to VM

## Deployment Instructions

### Step 1: Initialize Terraform
```bash
cd azure_vnet
terraform init
```
This downloads the Azure provider and initializes the working directory.

### Step 2: Validate Configuration
```bash
terraform validate
```
Validates the Terraform syntax and configuration.

### Step 3: Plan Deployment
```bash
terraform plan -out=tfplan
```
Shows what resources will be created. Review the output carefully.

### Step 4: Apply Configuration
```bash
terraform apply tfplan
```
Creates all resources in Azure. This typically takes 5-10 minutes.

### Step 5: Retrieve Output
```bash
terraform output
```
Displays important resource information like public IP address.

## Usage

### Access the VM via SSH
```bash
ssh sathvik@<public-ip-address>
```
Password: `Sathvik_azure@2026.`

### Monitor Resources
```bash
az resource list --resource-group sathvik-rg-1 --output table
```

### Check VM Status
```bash
az vm get-instance-view --resource-group sathvik-rg-1 --name sathvik-vm-1
```

## Security Considerations

⚠️ **Important Security Notes**:

1. **SSH Access**: Currently allows from any IP (0.0.0.0/0). Restrict in production:
   ```hcl
   source_address_prefix = "<your-ip>/32"
   ```

2. **Credentials**: 
   - Store passwords in Azure Key Vault for production
   - Consider using SSH keys instead of passwords
   - Never commit credentials to version control

3. **Network Security**:
   - Add additional NSG rules as needed
   - Use Application Gateway or Azure Firewall for advanced protection
   - Enable Azure DDoS Protection for production workloads

4. **Storage**:
   - Enable encryption at rest (default with Premium LRS)
   - Consider encrypted VM disks

## File Structure

```
azure_vnet/
├── vnet.tf              # Main Terraform configuration
├── terraform.tfstate    # State file (don't commit)
└── README.md           # This file
```

## State Management

- **terraform.tfstate**: Contains resource state (sensitive data)
- **terraform.tfstate.backup**: Backup of previous state
- ⚠️ Keep state files secure; never commit to public repositories
- For team collaboration, use remote state (Azure Storage, Terraform Cloud)

## Common Commands

| Command | Purpose |
|---------|---------|
| `terraform init` | Initialize working directory |
| `terraform validate` | Check configuration syntax |
| `terraform plan` | Preview changes |
| `terraform apply` | Deploy infrastructure |
| `terraform destroy` | Delete all resources |
| `terraform state list` | List managed resources |
| `terraform output` | Show output values |
| `terraform refresh` | Sync state with actual resources |

## Cleanup / Destroy

To remove all resources and stop incurring charges:

```bash
terraform destroy
```
Confirm the deletion when prompted. This will delete all resources managed by Terraform.

## Troubleshooting

### Provider Issues
```bash
terraform init -upgrade
```

### State Lock Issues
```bash
terraform force-unlock <LOCK_ID>
```

### VM Size Not Available
Check valid sizes for your region:
```bash
az vm list-sizes --location "Central India"
```

### Image Not Found
Verify available images:
```bash
az vm image list --publisher Canonical --offer UbuntuServer --all
```

## Estimated Costs

Monthly costs (approximate, Central India region):
- VM (Standard_B2ats_v2): ~$25-30
- Public IP (Static): ~$3-5
- Storage (Premium SSD): ~$10-15
- **Total: ~$40-50/month**

Costs vary by region and usage. Enable cost alerts in Azure.

## Outputs

Add to `vnet.tf` for useful outputs:
```hcl
output "public_ip_address" {
  value = azurerm_public_ip.public_ip.ip_address
}

output "vm_id" {
  value = azurerm_linux_virtual_machine.vm.id
}

output "private_ip_address" {
  value = azurerm_network_interface.nic.private_ip_address
}
```

## Additional Resources

- [Azure Terraform Provider Documentation](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs)
- [Terraform Best Practices](https://www.terraform.io/docs/cloud/overview.html)
- [Azure Well-Architected Framework](https://learn.microsoft.com/en-us/azure/architecture/framework/)
- [Azure Security Best Practices](https://learn.microsoft.com/en-us/azure/security/fundamentals/best-practices-and-patterns)

## Support

For issues or questions:
1. Check Terraform logs: `TF_LOG=DEBUG terraform apply`
2. Review Azure provider documentation
3. Check Azure Portal for resource status

## License

This project is provided as-is for learning and development purposes.

---

**Last Updated**: May 9, 2026
**Terraform Version**: 1.0+
**Azure Provider Version**: 4.71.0
