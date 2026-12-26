locals {
  common_tags = {
    Project     = "kubernetes-platform-aws"
    Environment = "lab"
    Cluster     = "k3s"
    ManagedBy   = "terraform"
    Owner       = "fiansoo"
  }
}
locals {
  agent_token_parameter = "/k3s/loginS/node-token"
}
