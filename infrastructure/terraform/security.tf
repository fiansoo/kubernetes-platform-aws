resource "aws_security_group" "k3s_server" {
  name   = "k3s-server-sg"
  vpc_id = aws_vpc.multi_node_vpc.id

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_security_group" "k3s_agent" {
  name   = "k3s-agent-sg"
  vpc_id = aws_vpc.multi_node_vpc.id

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_security_group_rule" "server_from_agent_api" {
  type                     = "ingress"
  from_port                = 6443
  to_port                  = 6443
  protocol                 = "tcp"
  security_group_id        = aws_security_group.k3s_server.id
  source_security_group_id = aws_security_group.k3s_agent.id
}

resource "aws_security_group_rule" "server_from_agent_flannel" {
  type                     = "ingress"
  from_port                = 8472
  to_port                  = 8472
  protocol                 = "udp"
  security_group_id        = aws_security_group.k3s_server.id
  source_security_group_id = aws_security_group.k3s_agent.id
}

resource "aws_security_group_rule" "server_from_agent_kubelet" {
  type                     = "ingress"
  from_port                = 10250
  to_port                  = 10250
  protocol                 = "tcp"
  security_group_id        = aws_security_group.k3s_server.id
  source_security_group_id = aws_security_group.k3s_agent.id
}

resource "aws_security_group_rule" "agent_from_server_flannel" {
  type                     = "ingress"
  from_port                = 8472
  to_port                  = 8472
  protocol                 = "udp"
  security_group_id        = aws_security_group.k3s_agent.id
  source_security_group_id = aws_security_group.k3s_server.id
}

resource "aws_security_group_rule" "agent_from_server_kubelet" {
  type                     = "ingress"
  from_port                = 10250
  to_port                  = 10250
  protocol                 = "tcp"
  security_group_id        = aws_security_group.k3s_agent.id
  source_security_group_id = aws_security_group.k3s_server.id
}
