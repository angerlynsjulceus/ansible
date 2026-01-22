output "master_public_ip" {
  value = aws_instance.master.public_ip
}

output "node_public_ips" {
  value = aws_instance.nodes[*].public_ip
}

output "master_private_ip" {
  value = aws_instance.master.private_ip
}

output "node_private_ips" {
  value = aws_instance.nodes[*].private_ip
}