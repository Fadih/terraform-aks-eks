# Data sources
data "aws_caller_identity" "current" {}

# Provider configurations
provider "aws" {
  region = var.aws_region
}

provider "kubernetes" {
  host                   = module.eks.cluster_endpoint
  cluster_ca_certificate = base64decode(module.eks.cluster_certificate_authority_data)
  
  exec {
    api_version = "client.authentication.k8s.io/v1beta1"
    command     = "aws"
    args = [
      "eks",
      "get-token",
      "--cluster-name",
      module.eks.cluster_name
    ]
  }
}

provider "helm" {
  kubernetes {
    host                   = module.eks.cluster_endpoint
    cluster_ca_certificate = base64decode(module.eks.cluster_certificate_authority_data)

    exec {
      api_version = "client.authentication.k8s.io/v1beta1"
      command     = "aws"
      args = [
        "eks",
        "get-token",
        "--cluster-name",
        module.eks.cluster_name
      ]
    }
  }
}

# Infrastructure Module (VPC + Security Groups)

module "infra" {
  source = "./modules/infra"

  vpcname         = "${var.cluster_name}-vpc"
  cidr         = var.vpc_cidr
  cluster_name = var.cluster_name

  private_subnets = var.private_subnets
  public_subnets  = var.public_subnets

  enable_nat_gateway   = true
  single_nat_gateway   = true
  enable_dns_hostnames = true
  enable_dns_support   = true

  public_subnet_tags = {
    "kubernetes.io/role/elb" = "1"
  }

  private_subnet_tags = {
    "kubernetes.io/role/internal-elb" = "1"
  }

  tags = var.tags
}

# EKS Module
module "eks" {
  depends_on = [module.infra]
  source     = "./modules/eks"

  cluster_name    = var.cluster_name
  cluster_version = var.cluster_version

  vpc = {
    vpc_id          = module.infra.vpc_id
    private_subnets = module.infra.private_subnets
  }

  eks_cluster_security_group_id = module.infra.eks_cluster_security_group_id

  tags = var.tags
}

# Kubernetes Module - Creates IAM role, service account, and ingress
# Note: Ingress will be created and ALB controller will process it once ready
# The ingress doesn't need to wait for helm - Kubernetes will queue it
module "kubernetes" {
  depends_on = [module.eks]
  source     = "./modules/kubernetes"

  cluster_name            = module.eks.cluster_name
  cluster_oidc_issuer_url = module.eks.cluster_oidc_issuer_url
  aws_region              = var.aws_region
  vpc_id                  = module.infra.vpc_id
  hello_world_service_name = "hello-world-app-nginx"
  hello_world_namespace     = "default"
  enable_https             = var.enable_https
  domain_name              = var.domain_name
  certificate_arn          = var.certificate_arn
  enable_external_dns      = var.enable_external_dns
  external_dns_hosted_zone_arns = var.external_dns_hosted_zone_arns
  external_dns_domain_filter    = var.external_dns_domain_filter
  external_dns_record_name     = var.external_dns_record_name

  tags = var.tags
}



# Helm Module (depends on EKS + Kubernetes for IAM role)
module "helm" {
  depends_on = [module.eks, module.kubernetes]
  source     = "./modules/helm"

  cluster_name                 = module.eks.cluster_name
  cluster_oidc_issuer_url      = module.eks.cluster_oidc_issuer_url
  aws_region                   = var.aws_region
  aws_lb_controller_iam_role_arn = module.kubernetes.aws_lb_controller_iam_role_arn
  vpc_id                       = module.infra.vpc_id
  enable_external_dns          = var.enable_external_dns
  external_dns_iam_role_arn    = module.kubernetes.external_dns_iam_role_arn
  external_dns_domain_filter   = var.external_dns_domain_filter

  tags = var.tags
}
