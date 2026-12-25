terraform {
  backend "s3" {
    bucket       = "fiansoo-terraform-state"
    key          = "kubernetes-platform-aws/multi-node/terraform.tfstate"
    region       = "eu-north-1"
    encrypt      = true
    use_lockfile = true
  }
}
