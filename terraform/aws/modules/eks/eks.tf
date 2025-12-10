module "eks" {
  source  = "terraform-aws-modules/eks/aws"
  version = "20.36.0"

  cluster_name    = var.cluster_name
  cluster_version = var.cluster_version

  cluster_endpoint_private_access       = true
  cluster_endpoint_public_access        = true # should be false. (set to true to make it easy to connect. will be changed later)
  cluster_additional_security_group_ids = [var.eks_cluster_security_group_id]

  vpc_id     = var.vpc.vpc_id
  subnet_ids = var.vpc.private_subnets

  enable_irsa = true # IAM Roles for Service Accounts

  cluster_ip_family = "ipv4"

  eks_managed_node_group_defaults = {
    disk_size = 50
  }

  #   kms_key_enable_default_policy = true
  #   kms_key_owners                = var.kms_key_owners

  enable_cluster_creator_admin_permissions = true
  #   access_entries                           = local.eks_access_entries_roles


  eks_managed_node_groups = {

    # this is the node group to run karpenter to start the other necessary nodes
    ondemand_eks = {
      name = "ondemand_eks"
      block_device_mappings = {
        xvda = {
          device_name = "/dev/xvda"
          ebs = {
            volume_size           = 50
            volume_type           = "gp3"
            iops                  = 3000
            throughput            = 150
            encrypted             = true
            delete_on_termination = true
          }
        }
      }
      desired_size = 1
      min_size     = 1
      max_size     = 3

      instance_types = ["t3.small"]
      capacity_type  = "ON_DEMAND"

      tags = merge(
        {
          ondemand = "true"
          clusterName = var.cluster_name

        },
        var.tags
      )
    }
  }

}