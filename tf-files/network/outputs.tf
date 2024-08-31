output "vpc_id" {
  value = aws_vpc.vpc.id
  description = "ID of the VPC"
}

output "subnet_1_id" {
  value = aws_subnet.private-subnet-1.id
  description = "Private subnet 1 ID"
}

output "subnet_2_id" {
  value = aws_subnet.private-subnet-2.id
  description = "Private subnet 2 ID"
}

output "subnet_3_id" {
  value = aws_subnet.private-subnet-3.id
  description = "Private subnet 3 ID"
}

output "public_subnet_id" {
  value = aws_subnet.public-subnet-1.id
  description = "Public subnet ID"
}

output "security_group_id_control" {
  value = aws_security_group.security-group-control-plane.id
  description = "Control plane security group ID"
}