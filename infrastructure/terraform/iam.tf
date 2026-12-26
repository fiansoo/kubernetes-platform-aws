locals {
  k3s_iam_roles = {
    server = {
      role_name    = "k3s-server-role"
      profile_name = "k3s-server-profile"
      ssm_actions  = ["ssm:PutParameter"]
    }
    agent = {
      role_name    = "k3s-agent-role"
      profile_name = "k3s-agent-profile"
      ssm_actions  = ["ssm:GetParameter"]
    }
  }
}

data "aws_caller_identity" "current" {}

resource "aws_iam_role" "k3s_node" {
  for_each = local.k3s_iam_roles
  name     = each.value.role_name

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "ec2.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })

  tags = local.common_tags
}

resource "aws_iam_role_policy_attachment" "k3s_ssm_core" {
  for_each   = aws_iam_role.k3s_node
  role       = each.value.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_role_policy" "k3s_ssm_token" {
  for_each = local.k3s_iam_roles
  name     = "${each.key}-ssm-token"
  role     = aws_iam_role.k3s_node[each.key].id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = each.value.ssm_actions
      Resource = "arn:aws:ssm:${var.aws_region}:${data.aws_caller_identity.current.account_id}:parameter${local.agent_token_parameter}"
    }]
  })
}

resource "aws_iam_instance_profile" "k3s_node" {
  for_each = local.k3s_iam_roles
  name     = each.value.profile_name
  role     = aws_iam_role.k3s_node[each.key].name

  tags = local.common_tags
}
