# Get the OIDC Provider created by EKS module
data "aws_iam_openid_connect_provider" "eks" {
  url = var.cluster_oidc_issuer_url
}

# IAM Role for AWS Load Balancer Controller using IRSA
data "aws_iam_policy_document" "aws_lb_controller_assume_role" {
  statement {
    effect = "Allow"

    principals {
      type        = "Federated"
      identifiers = [data.aws_iam_openid_connect_provider.eks.arn]
    }

    actions = ["sts:AssumeRoleWithWebIdentity"]

    condition {
      test     = "StringEquals"
      variable = "${replace(var.cluster_oidc_issuer_url, "https://", "")}:sub"
      values   = ["system:serviceaccount:kube-system:aws-load-balancer-controller"]
    }

    condition {
      test     = "StringEquals"
      variable = "${replace(var.cluster_oidc_issuer_url, "https://", "")}:aud"
      values   = ["sts.amazonaws.com"]
    }
  }
}

# IAM Role for AWS Load Balancer Controller
resource "aws_iam_role" "aws_lb_controller" {
  name               = "${var.cluster_name}-aws-load-balancer-controller"
  assume_role_policy = data.aws_iam_policy_document.aws_lb_controller_assume_role.json

  tags = merge(
    var.tags,
    {
      Name = "${var.cluster_name}-aws-load-balancer-controller"
    }
  )
}

# Attach AWS managed policy for Load Balancer Controller
resource "aws_iam_role_policy_attachment" "aws_lb_controller" {
  policy_arn = "arn:aws:iam::aws:policy/ElasticLoadBalancingFullAccess"
  role       = aws_iam_role.aws_lb_controller.name
}

# Custom IAM policy for AWS Load Balancer Controller with EC2 permissions
data "aws_iam_policy_document" "aws_lb_controller_ec2" {
  # EC2 read permissions for subnet discovery and resource description
  statement {
    effect = "Allow"
    actions = [
      "ec2:DescribeAvailabilityZones",
      "ec2:DescribeAccountAttributes",
      "ec2:DescribeInternetGateways",
      "ec2:DescribeVpcs",
      "ec2:DescribeVpcPeeringConnections",
      "ec2:DescribeSubnets",
      "ec2:DescribeSecurityGroups",
      "ec2:DescribeInstances",
      "ec2:DescribeNetworkInterfaces",
      "ec2:DescribeTags",
      "ec2:DescribeRouteTables"
    ]
    resources = ["*"]
  }

  # EC2 write permissions for security group management
  statement {
    effect = "Allow"
    actions = [
      "ec2:CreateSecurityGroup",
      "ec2:CreateTags",
      "ec2:DeleteSecurityGroup",
      "ec2:AuthorizeSecurityGroupIngress",
      "ec2:AuthorizeSecurityGroupEgress",
      "ec2:RevokeSecurityGroupIngress",
      "ec2:RevokeSecurityGroupEgress",
      "ec2:UpdateSecurityGroupRuleDescriptionsIngress",
      "ec2:UpdateSecurityGroupRuleDescriptionsEgress"
    ]
    resources = ["*"]
  }

  # WAF and Shield read permissions (optional but recommended)
  statement {
    effect = "Allow"
    actions = [
      "wafv2:GetWebACLForResource",
      "waf-regional:GetWebACLForResource",
      "shield:GetSubscriptionState"
    ]
    resources = ["*"]
  }
}

resource "aws_iam_role_policy" "aws_lb_controller_ec2" {
  name   = "${var.cluster_name}-aws-load-balancer-controller-ec2"
  role   = aws_iam_role.aws_lb_controller.name
  policy = data.aws_iam_policy_document.aws_lb_controller_ec2.json
}

# IAM Role for External DNS using IRSA
data "aws_iam_policy_document" "external_dns_assume_role" {
  statement {
    effect = "Allow"

    principals {
      type        = "Federated"
      identifiers = [data.aws_iam_openid_connect_provider.eks.arn]
    }

    actions = ["sts:AssumeRoleWithWebIdentity"]

    condition {
      test     = "StringEquals"
      variable = "${replace(var.cluster_oidc_issuer_url, "https://", "")}:sub"
      values   = ["system:serviceaccount:kube-system:external-dns"]
    }

    condition {
      test     = "StringEquals"
      variable = "${replace(var.cluster_oidc_issuer_url, "https://", "")}:aud"
      values   = ["sts.amazonaws.com"]
    }
  }
}

# IAM Role for External DNS
resource "aws_iam_role" "external_dns" {
  count              = var.enable_external_dns ? 1 : 0
  name               = "${var.cluster_name}-external-dns"
  assume_role_policy = data.aws_iam_policy_document.external_dns_assume_role.json

  tags = merge(
    var.tags,
    {
      Name = "${var.cluster_name}-external-dns"
    }
  )
}

# IAM Policy for External DNS - Route 53 permissions
data "aws_iam_policy_document" "external_dns" {
  statement {
    effect = "Allow"
    actions = [
      "route53:ChangeResourceRecordSets"
    ]
    resources = var.external_dns_hosted_zone_arns
  }

  statement {
    effect = "Allow"
    actions = [
      "route53:ListHostedZones",
      "route53:ListResourceRecordSets",
      "route53:ListTagsForResource"
    ]
    resources = ["*"]
  }
}

resource "aws_iam_role_policy" "external_dns" {
  count  = var.enable_external_dns ? 1 : 0
  name   = "${var.cluster_name}-external-dns"
  role   = aws_iam_role.external_dns[0].name
  policy = data.aws_iam_policy_document.external_dns.json
}

