# Terraform Infrastructure as Code - AWS & Azure Kubernetes Deployments

This repository contains Terraform configurations for deploying production-ready Kubernetes clusters on both **AWS (EKS)** and **Azure (AKS)**, with complete infrastructure automation including networking, ingress controllers, DNS management, and sample applications.

## Repository Overview

This repository provides infrastructure-as-code templates for:

- **AWS EKS Deployment**: Complete EKS cluster with ALB Ingress Controller, External-DNS, and sample applications
- **Azure AKS Deployment**: Complete AKS cluster with Application Gateway Ingress Controller (AGIC), External-DNS, and sample applications

Both deployments include:
- ✅ Managed Kubernetes clusters (EKS/AKS)
- ✅ Network infrastructure (VPC/VNet, subnets, security groups)
- ✅ Ingress controllers (ALB/AGIC)
- ✅ Automatic DNS management (External-DNS)
- ✅ Workload identity/IAM integration
- ✅ Sample Hello World application
- ✅ Helm chart deployments
- ✅ Terraform state management with remote backends

---

## AWS (EKS) Deployment

### Architecture Overview

The AWS deployment creates a complete EKS cluster with integrated networking, load balancing, and DNS management.

### Infrastructure Components

#### 1. **Networking (VPC Module)**
- **VPC**: Custom VPC with configurable CIDR block
- **Subnets**:
    - Private subnets for EKS nodes
    - Public subnets for load balancers
    - NAT Gateway for outbound internet access
- **Security Groups**:
    - EKS cluster security group
    - Node group security group
    - ALB security group
- **Route Tables**: Configured for public/private subnet routing

#### 2. **EKS Cluster**
- **Managed EKS Cluster**: Latest Kubernetes version support
- **Node Groups**:
    - Configurable instance types and sizes
    - Auto-scaling support
    - IAM roles for service accounts (IRSA) enabled
- **Cluster Add-ons**:
    - VPC CNI
    - CoreDNS
    - kube-proxy
    - EBS CSI driver

#### 3. **Ingress & Load Balancing**
- **AWS Load Balancer Controller**:
    - Deployed via Helm
    - Manages Application Load Balancers (ALB)
    - Supports both internet-facing and internal ALBs
- **Ingress Resources**: Kubernetes ingress with ALB annotations

#### 4. **DNS Management**
- **External-DNS**:
    - Automatically creates Route53 DNS records
    - Monitors ingress and service resources
    - Supports multiple domain filters
- **Route53 Integration**:
    - IAM roles for External-DNS
    - Automatic record creation/cleanup

#### 5. **Application Deployment**
- **Hello World App**: Sample nginx-based application
- **Helm Charts**: Managed via Terraform Helm provider
- **Service & Ingress**: Configured with External-DNS annotations

### Key Features

- **IAM Roles for Service Accounts (IRSA)**: Secure pod-to-AWS-service communication
- **Auto-scaling**: EKS node groups with configurable min/max nodes
- **High Availability**: Multi-AZ deployment support
- **Security**: Network isolation, security groups, encrypted EBS volumes
- **Cost Optimization**: NAT Gateway configuration, instance type selection

### Configuration Files

- `terraform/aws/main.tf` - Main configuration
- `terraform/aws/variables.tf` - Variable definitions
- `terraform/aws/modules/eks/` - EKS cluster module
- `terraform/aws/modules/infra/` - VPC and networking module
- `terraform/aws/modules/kubernetes/` - Kubernetes resources module
- `terraform/aws/modules/helm/` - Helm chart deployments

### Prerequisites

- AWS CLI configured with appropriate credentials
- Terraform >= 1.3
- kubectl
- Helm 3.x
- AWS IAM permissions for EKS, VPC, Route53, etc.

### Quick Start

```bash
cd terraform/aws
terraform init
terraform plan
terraform apply
```

---

## Azure (AKS) Deployment

### Architecture Overview

The Azure deployment creates a complete AKS cluster with Application Gateway, integrated DNS management, and workload identity integration.

### Infrastructure Components

#### 1. **Networking (VNet Module)**
- **Virtual Network (VNet)**: Configurable address space
- **Subnets**:
    - AKS node pool subnet
    - Application Gateway subnet
    - Network security groups for traffic control
- **Network Security Groups**:
    - Inbound/outbound rules
    - Integration with AKS and App Gateway

#### 2. **DNS Zone**
- **Azure DNS Zone**: Public DNS zone for domain management
- **Name Servers**: Azure-managed nameservers
- **DNS Records**: Managed by External-DNS automatically

#### 3. **AKS Cluster**
- **Managed AKS Cluster**: Latest Kubernetes version support
- **Node Pools**:
    - Configurable VM sizes
    - Auto-scaling support
    - System-assigned managed identity
- **Features**:
    - OIDC issuer enabled
    - Workload Identity enabled
    - Azure CNI networking

#### 4. **Application Gateway**
- **Application Gateway v2**: Standard_v2 SKU
- **Public IP**: Static public IP address
- **Backend Pools**: Configured by AGIC automatically
- **HTTP Listeners**: Configured for ingress traffic
- **Role Assignments**: AKS identity has Contributor access

#### 5. **Application Gateway Ingress Controller (AGIC)**
- **AKS Addon**: Enabled via Azure CLI (addon method)
- **Automatic Configuration**: Syncs Kubernetes ingress to App Gateway
- **Managed Identity**: Uses AKS system-assigned identity
- **Backend Health**: Automatic health checks and routing

#### 6. **DNS Management**
- **External-DNS**:
    - Automatically creates Azure DNS records
    - Monitors ingress resources
    - Supports domain filtering
- **Managed Identity Integration**:
    - User-assigned managed identity for External-DNS
    - Workload Identity federation
    - VMSS identity assignment for IMDS access
- **Role Assignments**: DNS Zone Contributor role on DNS zone

#### 7. **Application Deployment**
- **Hello World App**: Sample nginx-based application
- **Helm Charts**: External-DNS and Hello World via Helm
- **Ingress**: Configured with AGIC and External-DNS annotations

### Key Features

- **Workload Identity**: Secure pod-to-Azure-service communication
- **Managed Identity**: Both system-assigned and user-assigned identities
- **AGIC Integration**: Native Application Gateway integration
- **Automatic DNS**: External-DNS with Azure DNS integration
- **VMSS Identity Assignment**: Automatic assignment of managed identity to node pool VMSS
- **High Availability**: Multi-zone support, load balancing

### Configuration Files

- `terraform/azure/main.tf` - Main configuration
- `terraform/azure/variables.tf` - Variable definitions
- `terraform/azure/modules/aks/` - AKS cluster module
- `terraform/azure/modules/infra/` - VNet and DNS module
- `terraform/azure/modules/app_gateway/` - Application Gateway module
- `terraform/azure/modules/kubernetes/` - Kubernetes resources and External-DNS setup
- `terraform/azure/modules/helm/` - Helm chart deployments

### Prerequisites

- Azure CLI installed and logged in (`az login`)
- Terraform >= 1.3
- kubectl
- Helm 3.x
- Azure subscription with appropriate permissions
- Azure CLI extensions: `aks-preview` (for AGIC addon)

### Quick Start

```bash
cd terraform/azure
terraform init
terraform plan
terraform apply
```

### Important Notes

#### AGIC Addon Configuration
- AGIC is enabled via AKS addon (not Helm) due to repository availability
- The addon is configured using a `null_resource` with Azure CLI
- Requires Azure CLI to be installed and authenticated

#### External-DNS Managed Identity
- External-DNS uses managed identity extension (IMDS) for authentication
- The managed identity is automatically assigned to the AKS node pool VMSS
- This is handled via `null_resource` in the kubernetes module

#### DNS Zone Configuration
- The DNS zone (`fadi-dev.io` by default) must have nameservers configured at the domain registrar
- External-DNS will automatically create DNS records for ingress resources
- See `terraform/azure/BACKEND_SETUP.md` for backend configuration details

---

## Common Features (Both AWS & Azure)

### Infrastructure as Code
- **Terraform**: All infrastructure defined as code
- **Modular Design**: Reusable modules for different components
- **Remote State**: State stored in cloud backends (S3/Azure Storage)
- **State Locking**: Prevents concurrent modifications

### Kubernetes Resources
- **Ingress Controllers**: Cloud-native ingress solutions
- **External-DNS**: Automatic DNS record management
- **Sample Applications**: Hello World app for testing
- **RBAC**: Proper role-based access control

### Security
- **Network Isolation**: Private subnets for workloads
- **Identity Integration**: IAM/Managed Identity for service access
- **Encryption**: Data encryption at rest and in transit
- **Security Groups/NSGs**: Network-level security controls

### Monitoring & Operations
- **CloudWatch/Log Analytics**: Log aggregation
- **Health Checks**: Automatic health monitoring
- **Auto-scaling**: Automatic resource scaling
- **Backup**: State file versioning

---

## Directory Structure

```
.
├── README.md                    # This file
└── terraform/
    ├── aws/
    │   ├── main.tf                    # Main AWS configuration
    │   ├── variables.tf               # AWS variables
    │   ├── outputs.tf                 # AWS outputs
    │   ├── terraform.tf               # Terraform & backend config
    │   ├── setup-backend.sh           # Backend setup script
    │   └── modules/
    │       ├── eks/                   # EKS cluster module
    │       ├── infra/                 # VPC & networking module
    │       ├── kubernetes/            # K8s resources module
    │       └── helm/                  # Helm charts module
    │
    └── azure/
        ├── main.tf                    # Main Azure configuration
        ├── variables.tf               # Azure variables
        ├── outputs.tf                 # Azure outputs
        ├── terraform.tf               # Terraform & backend config
        ├── setup-backend.sh           # Backend setup script
        ├── BACKEND_SETUP.md          # Backend setup guide
        └── modules/
            ├── aks/                   # AKS cluster module
            ├── infra/                 # VNet & DNS module
            ├── app_gateway/           # Application Gateway module
            ├── kubernetes/            # K8s resources & External-DNS module
            └── helm/                  # Helm charts module
```

---

## Getting Started

### Prerequisites (Both Platforms)

1. **Terraform** >= 1.3
2. **kubectl** (latest version)
3. **Helm** 3.x
4. **Cloud CLI**:
    - AWS: `aws-cli` configured with credentials
    - Azure: `az` CLI logged in with `az login`

### Initial Setup

1. **Clone the repository**
2. **Configure variables**: Edit `variables.tf` in the respective platform directory
3. **Set up backend**: Configure remote state (see platform-specific docs)
4. **Initialize Terraform**: `terraform init`
5. **Review plan**: `terraform plan`
6. **Apply**: `terraform apply`

### Platform-Specific Setup

#### AWS
- Configure AWS credentials (`aws configure`)
- Set up S3 bucket and DynamoDB table for state (or use `setup-backend.sh`)
- Ensure IAM permissions for EKS, VPC, Route53

#### Azure
- Log in to Azure (`az login`)
- Set up Azure Storage Account for state (see `terraform/azure/BACKEND_SETUP.md`)
- Ensure subscription permissions for AKS, Networking, DNS
- Install `aks-preview` extension: `az extension add --name aks-preview`

---

## Variables

### Common Variables (Both Platforms)
- `cluster_name` - Name of the Kubernetes cluster
- `cluster_version` - Kubernetes version
- `enable_external_dns` - Enable External-DNS
- `external_dns_record_name` - DNS record name for application

### AWS-Specific Variables
- `aws_region` - AWS region
- `vpc_cidr` - VPC CIDR block
- `private_subnets` - Private subnet CIDRs
- `public_subnets` - Public subnet CIDRs

### Azure-Specific Variables
- `azure_region` - Azure region
- `resource_group_name` - Resource group name
- `vnet_address_space` - VNet address space
- `dns_zone_name` - DNS zone name
- `node_resource_group` - AKS node resource group name

See `variables.tf` in each platform directory for complete variable documentation.

---

## Outputs

### AWS Outputs
- Cluster endpoint
- Cluster name
- VPC ID
- Subnet IDs
- Load balancer DNS name

### Azure Outputs
- Cluster endpoint
- Cluster name
- Application Gateway public IP
- DNS zone name servers
- Resource group names

See `outputs.tf` in each platform directory for complete output documentation.

---

## Maintenance & Updates

### Updating Kubernetes Version
1. Update `cluster_version` variable
2. Run `terraform plan` to review changes
3. Apply changes: `terraform apply`

### Adding New Applications
1. Create Helm chart or Kubernetes manifests
2. Add to appropriate module (helm/kubernetes)
3. Configure ingress with External-DNS annotations
4. Apply changes

### Scaling
- **AWS**: Update node group `min_count`/`max_count` in variables
- **Azure**: Update node pool configuration in variables
- Apply changes: `terraform apply`

---

## Troubleshooting

### Common Issues

#### DNS Not Resolving
- **AWS**: Check Route53 hosted zone configuration
- **Azure**: Verify nameservers configured at domain registrar
- Check External-DNS pod logs: `kubectl logs -n kube-system -l app.kubernetes.io/name=external-dns`

#### Ingress Not Working
- **AWS**: Verify ALB controller pod is running
- **Azure**: Check AGIC addon status: `az aks show --query addonProfiles.ingressApplicationGateway`
- Check ingress status: `kubectl get ingress -A`

#### Authentication Issues
- **AWS**: Verify IRSA configuration and IAM roles
- **Azure**: Check managed identity assignments and role assignments

---


## License

[Fadi Hussein]

