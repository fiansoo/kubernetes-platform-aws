resource "aws_instance" "master_server" {
  ami                    = data.aws_ami.ubuntu.id
  subnet_id              = aws_subnet.private_subnet.id
  instance_type          = var.instance_type
  private_ip             = "10.42.1.110"
  vpc_security_group_ids = [aws_security_group.k3s_server.id]
  user_data = templatefile(
    "${path.module}/../../provisioning/scripts/install-server.sh",
    {
      parameter_name = local.agent_token_parameter
      aws_region     = var.aws_region
      node_name      = "loginS"
    }
  )
  iam_instance_profile = aws_iam_instance_profile.k3s_node["server"].name
  tags = merge(local.common_tags, {
    Name = "loginS"
    Role = "server"
  })
}

resource "aws_instance" "agent_server" {
  ami                    = data.aws_ami.ubuntu.id
  subnet_id              = aws_subnet.private_subnet.id
  instance_type          = var.instance_type
  private_ip             = "10.42.1.111"
  iam_instance_profile   = aws_iam_instance_profile.k3s_node["agent"].name
  vpc_security_group_ids = [aws_security_group.k3s_agent.id]
  user_data = templatefile(
    "${path.module}/../../provisioning/scripts/install-agent.sh",
    {
      parameter_name = local.agent_token_parameter
      aws_region     = var.aws_region
      server_ip      = aws_instance.master_server.private_ip
      node_name      = "loginSW"
    }
  )
  tags = merge(local.common_tags, {
    Name = "loginSW"
    Role = "agent"
  })
}
