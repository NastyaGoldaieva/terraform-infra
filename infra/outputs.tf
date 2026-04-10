output "web_server_public_ip" {
  value = aws_instance.web_server.public_ip
}

output "app_public_ip" {
  value = aws_instance.app.public_ip
}

output "web_dns" {
  value = aws_route53_record.web_a.fqdn
}

output "app_dns" {
  value = aws_route53_record.app_a.fqdn
}

output "route53_ns" {
  value = aws_route53_zone.delegated.name_servers
}