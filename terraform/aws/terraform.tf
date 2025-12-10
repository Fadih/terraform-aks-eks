terraform {
  required_version = "~> 1.3"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "2.38.0"
    }
    helm = {
      source  = "hashicorp/helm"
      version = "~> 2.11"
    }
  }

  backend "s3" {
    bucket         = "terraform-state-fadi"  # Replace with your bucket name
    key            = "eks-cluster/terraform.tfstate"
    region         = "us-east-1"                    # Replace with your region
    encrypt        = true
    dynamodb_table = "terraform-state-lock-fadi"         # Optional: for state locking
  }
}