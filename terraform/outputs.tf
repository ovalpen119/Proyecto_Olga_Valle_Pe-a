
output "frontend1_ip" {
  description = "IP elastica del Frontend 1"
  value       = aws_eip.frontend1_eip.public_ip
}

output "frontend2_ip" {
  description = "IP elastica del Frontend 2"
  value       = aws_eip.frontend2_eip.public_ip
}

output "backend_ip" {
  description = "IP elastica del Backend"
  value       = aws_eip.backend_eip.public_ip
}

output "balanceador_ip" {
  description = "IP elastica del Balanceador"
  value       = aws_eip.balanceador_eip.public_ip
}

output "nfs_ip" {
  description = "IP elastica del servidor NFS"
  value       = aws_eip.nfs_eip.public_ip
}
