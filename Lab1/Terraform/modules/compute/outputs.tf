output "public_instance_ip" {
  description = "Public IP của server ngoài (Dùng để SSH vào)"
  value       = aws_instance.public_server.public_ip
}

output "private_instance_ip" {
  description = "Private IP của server trong (Dùng để test kết nối)"
  value       = aws_instance.private_server.private_ip
}