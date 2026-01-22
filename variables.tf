variable "allowed_ssh_cidr" {
  description = "CIDR block allowed for SSH access"
  type        = string
  default     = "0.0.0.0/0"  # Temporary - allows all IPs
}

variable "key_name" {
  description = "AWS key pair name for EC2 instances"
  type        = string
  default     = "ansible"
}