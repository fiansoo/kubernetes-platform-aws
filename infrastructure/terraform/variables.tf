variable "vpc_cidr" {
  description = "IPv4 CIDR block for the Kubernetes VPC"
  type        = string
  default     = "10.42.0.0/16"
}

variable "subnet_cidr" {
  description = "IPv4 CIDR block for Kubernetes nodes"
  type        = string
  default     = "10.42.1.0/24"
}

variable "instance_type" {
  description = "Instance type of the ec2"
  type        = string
  default     = "t3.micro"
}
variable "aws_region" {
  type    = string
  default = "eu-north-1"
}
