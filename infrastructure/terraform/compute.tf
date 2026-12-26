resource "aws_instance" "master_server" {
  ami           = data.aws_ami.ubuntu.id
  subnet_id     = aws_subnet.private_subnet.id
  instance_type = var.instance_type
  private_ip    = "10.42.1.110"
  user_data = templatefile(
    "${path.module}/../../provisioning/scripts/install-server.sh",
    {
      parameter_name = local.agent_token_parameter
      aws_region     = var.aws_region
    }
  )
  tags = merge(local.common_tags, {
    Name = "loginS"
    Role = "server"
  })
}

resource "aws_instance" "agent_server" {
  ami           = data.aws_ami.ubuntu.id
  subnet_id     = aws_subnet.private_subnet.id
  instance_type = var.instance_type
  private_ip    = "10.42.1.111"

  user_data = templatefile(
    "${path.module}/../../provisioning/scripts/install-agent.sh",
    {
      parameter_name = local.agent_token_parameter
      aws_region     = var.aws_region
      server_ip      = aws_instance.master_server.private_ip
    }
  )
  tags = merge(local.common_tags, {
    Name = "loginSW"
    Role = "agent"
  })
}
