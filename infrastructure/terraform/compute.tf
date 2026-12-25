resource "aws_instance" "master_server" {
  ami           = data.aws_ami.ubuntu.id
  subnet_id     = aws_subnet.private_subnet.id
  instance_type = var.instance_type
  private_ip    = "10.42.1.110"
  user_data     = file("../../provisioning/scripts/install-server.sh")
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

  tags = merge(local.common_tags, {
    Name = "loginSW"
    Role = "agent"
  })
}
