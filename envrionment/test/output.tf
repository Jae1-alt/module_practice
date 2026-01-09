output "vpc_id" {
  description = "ID of the created VPC"
  value       = module.test_vpc.vpc_id
}

output "aws_public_subnet_id" {
  description = "ID(s) for public subnets created"
  value       = module.test_vpc.public_subnet_id
}

output "aws_private_subnet_id" {
  description = "ID(s) for private subnets created"
  value       = module.test_vpc.private_subnet_id
}

output "az_list" {
  description = "A list of available AZ's for the region"
  value       = module.test_vpc.available_azs
}

output "instance_private_ip" {
  description = "Private IP for creatd instances"
  value       = module.ec2_plus.instance_private_ips
}

output "instance_private_dns" {
  description = "Private DNS for created instacnes"
  value       = module.ec2_plus.instance_private_dns
}
