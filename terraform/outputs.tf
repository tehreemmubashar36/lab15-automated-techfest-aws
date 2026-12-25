output "web_server_public_ips" {
  description = "Public IP addresses of the web servers"
  value       = aws_instance.web_server[*].public_ip
}

output "web_server_private_ips" {
  description = "Private IP addresses of the web servers"
  value       = aws_instance.web_server[*].private_ip
}

output "load_balancer_public_ip" {
  description = "Public IP address of the Nginx load balancer"
  value       = aws_instance.load_balancer.public_ip
}
