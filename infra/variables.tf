variable "aws_region" {
  type    = string
  default = "eu-central-1"
}

variable "cloudflare_api_token" {
  type      = string
  sensitive = true
}

variable "domain_name" {
  type = string
}

variable "subdomain_name" {
  type    = string
  default = "infra"
}

variable "my_ip" {
  type = string
}

variable "instance_type" {
  type    = string
  default = "t2.micro"
}

variable "public_key_path" {
  type = string
}