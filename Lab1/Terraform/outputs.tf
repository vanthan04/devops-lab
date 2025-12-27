output "public_server_ip" {
  description = "IP để SSH vào con Public Server"
  value       = module.compute.public_instance_ip
}

output "private_server_ip" {
  description = "IP nội bộ của con Private Server"
  value       = module.compute.private_instance_ip
}