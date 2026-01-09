
module "test_vpc" {
  source = "../../modules/vpc_networking"

  #vpc and general info
  vpc_name    = "DAGWs"
  vpc_cidr    = "10.190.0.0/16"
  environment = "No LIZZO & No DANK"
  owner       = "Jae"

  #subnets
  public_subnets_config = {
    "public_subnet_1" = {
      az_index  = 0
      newbits   = 8
      netnum    = 9
      is_public = true
    }

  }

  private_subnets_config = {
    "private_subnet_1" = {
      az_index     = 0
      newbits      = 8
      netnum       = 69
      needs_nat_gw = false
    }

    "private_subnet_2" = {
      az_index     = 1
      newbits      = 8
      netnum       = 96
      needs_nat_gw = false
    }

  }

  # igw
  enable_igw = true

  #eip & nat gateway, if any private_subnet_config has needs_nat_gw = true, this must be true
  enable_nat_gateway = false

}

module "ec2_plus" {
  source = "../../modules/ec2_plus"

  # ec2 config
  instance_type     = "t3.micro"
  subnet_id         = module.test_vpc.private_subnet_id[0]
  instance_name     = "test1"
  public_ip_address = false
  # ami filter in this module sets defualt ami to the latest version of al2023-ami-2023.*-kernel-*-x86_64

  #vpc and security group config
  vpc_id         = module.test_vpc.vpc_id
  create_sg      = true
  sg_description = "First test security group."



}

