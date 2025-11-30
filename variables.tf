variable "aws_region" {
  description = "AWS region to deploy into"
  type        = string
  # Use the region you’re actually using; 13.233.x.x is ap-south-1 (Mumbai)
  default     = "ap-south-1"
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.micro"
}

variable "public_key_path" {
  description = "Path to your SSH public key (.pub file)"
  type        = string
}
