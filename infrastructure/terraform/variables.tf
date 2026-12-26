variable "cidr_block" {
  description = "CIDR block for bouth the vpc and ec2"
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
