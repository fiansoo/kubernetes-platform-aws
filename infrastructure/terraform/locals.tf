locals {
  common_tags = {
    Project     = "kubernetes-platform-aws"
    Environment = "lab"
    Cluster     = "k3s"
    ManagedBy   = "terraform"
    Owner       = "fiansoo"
  }
}
