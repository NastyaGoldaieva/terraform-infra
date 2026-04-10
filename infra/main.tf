data "aws_vpc" "default" {
  default = true
}

data "aws_subnets" "default" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default.id]
  }
}

data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

data "cloudflare_zone" "main" {
  name = var.domain_name
}

locals {
  delegated_zone_name = "${var.subdomain_name}.${var.domain_name}"
}

resource "aws_key_pair" "terraform_key" {
  key_name   = "terraform-key"
  public_key = file(var.public_key_path)
}

resource "aws_security_group" "web_sg" {
  name        = "web-server-sg"
  description = "Security group for web server"
  vpc_id      = data.aws_vpc.default.id

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.my_ip]
  }

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "web_server_sg"
  }
}

resource "aws_security_group" "app_sg" {
  name        = "app-server-sg"
  description = "Security group for app server"
  vpc_id      = data.aws_vpc.default.id

  ingress {
    from_port       = 8080
    to_port         = 8080
    protocol        = "tcp"
    security_groups = [aws_security_group.web_sg.id]
  }

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.my_ip]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "app_sg"
  }
}

resource "aws_instance" "web_server" {
  ami                         = data.aws_ami.amazon_linux.id
  instance_type               = var.instance_type
  subnet_id                   = data.aws_subnets.default.ids[0]
  vpc_security_group_ids      = [aws_security_group.web_sg.id]
  key_name                    = aws_key_pair.terraform_key.key_name
  associate_public_ip_address = true

  tags = {
    Name = "web_server"
  }
}

resource "aws_instance" "app" {
  ami                         = data.aws_ami.amazon_linux.id
  instance_type               = var.instance_type
  subnet_id                   = data.aws_subnets.default.ids[0]
  vpc_security_group_ids      = [aws_security_group.app_sg.id]
  key_name                    = aws_key_pair.terraform_key.key_name
  associate_public_ip_address = true

  tags = {
    Name = "app"
  }
}

resource "aws_route53_zone" "delegated" {
  name = local.delegated_zone_name
}

resource "cloudflare_record" "delegate_ns_1" {
  zone_id = data.cloudflare_zone.main.id
  name    = var.subdomain_name
  type    = "NS"
  value   = aws_route53_zone.delegated.name_servers[0]
  ttl     = 3600
}

resource "cloudflare_record" "delegate_ns_2" {
  zone_id = data.cloudflare_zone.main.id
  name    = var.subdomain_name
  type    = "NS"
  value   = aws_route53_zone.delegated.name_servers[1]
  ttl     = 3600
}

resource "cloudflare_record" "delegate_ns_3" {
  zone_id = data.cloudflare_zone.main.id
  name    = var.subdomain_name
  type    = "NS"
  value   = aws_route53_zone.delegated.name_servers[2]
  ttl     = 3600
}

resource "cloudflare_record" "delegate_ns_4" {
  zone_id = data.cloudflare_zone.main.id
  name    = var.subdomain_name
  type    = "NS"
  value   = aws_route53_zone.delegated.name_servers[3]
  ttl     = 3600
}

resource "aws_route53_record" "web_a" {
  zone_id = aws_route53_zone.delegated.zone_id
  name    = "web"
  type    = "A"
  ttl     = 300
  records = [aws_instance.web_server.public_ip]
}

resource "aws_route53_record" "app_a" {
  zone_id = aws_route53_zone.delegated.zone_id
  name    = "app"
  type    = "A"
  ttl     = 300
  records = [aws_instance.app.public_ip]
}