# outputs.tf
output "linux_public_ip" {
  description = "Public IP of Linux web server"
  value       = aws_instance.linux_web.public_ip
}

output "linux_public_dns" {
  description = "Public DNS of Linux web server"
  value       = aws_instance.linux_web.public_dns
}

output "windows_public_ip" {
  description = "Public IP of Windows web server"
  value       = aws_instance.windows_web.public_ip
}

output "windows_public_dns" {
  description = "Public DNS of Windows web server"
  value       = aws_instance.windows_web.public_dns
}

output "linux_web_url" {
  description = "URL to access Linux web server"
  value       = "http://${aws_instance.linux_web.public_ip}"
}

output "windows_web_url" {
  description = "URL to access Windows web server"
  value       = "http://${aws_instance.windows_web.public_ip}"
}

output "linux_ssh_command" {
  description = "SSH command for Linux instance"
  value       = "ssh -i ~/.ssh/id_rsa ec2-user@${aws_instance.linux_web.public_ip}"
}

output "vpc_id" {
  description = "VPC ID"
  value       = aws_vpc.main.id
}

output "linux_security_group_id" {
  description = "Security Group ID for Linux instance"
  value       = aws_security_group.linux_sg.id
}

output "windows_security_group_id" {
  description = "Security Group ID for Windows instance"
  value       = aws_security_group.windows_sg.id
}