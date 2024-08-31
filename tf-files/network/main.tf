provider "aws" {
  region = "us-east-2"
}

resource "aws_vpc" "vpc" {
  cidr_block       = "10.0.0.0/22"
  instance_tenancy = "default"

  enable_dns_hostnames = true
  enable_dns_support = true

  tags = {
    Name = "dso-eks-vpc"
  }
}

resource "aws_subnet" "private-subnet-1" {
  vpc_id = aws_vpc.vpc.id

  cidr_block = "10.0.1.0/24"
  availability_zone = "us-east-2a"

  tags = {
    Name = "dso-eks-pvtsnet-2a"
    "kubernetes.io/role/internal-elb" = "1"
  }
}

resource "aws_subnet" "private-subnet-2" {
  vpc_id = aws_vpc.vpc.id

  cidr_block = "10.0.2.0/24"
  availability_zone = "us-east-2b"

  tags = {
    Name = "dso-eks-pvtsnet-2b"
    "kubernetes.io/role/internal-elb" = "1"
  }
}

resource "aws_subnet" "private-subnet-3" {
  vpc_id = aws_vpc.vpc.id

  cidr_block = "10.0.3.0/24"
  availability_zone = "us-east-2c"

  tags = {
    Name = "dso-eks-pvtsnet-2c"
    "kubernetes.io/role/internal-elb" = "1"
  }
}

resource "aws_subnet" "public-subnet-1" {
  vpc_id = aws_vpc.vpc.id

  cidr_block = "10.0.0.0/24"
  availability_zone = "us-east-2a"

  tags = {
    Name = "dso-eks-pubsnet-2a"
  }
}

resource "aws_internet_gateway" "internet-gateway" {

  tags = {
    Name = "dso-eks-igw"
  }
}

resource "aws_internet_gateway_attachment" "attach-igw" {
  vpc_id = aws_vpc.vpc.id
  internet_gateway_id = aws_internet_gateway.internet-gateway.id
}

resource "aws_route_table" "route-table" {
  vpc_id = aws_vpc.vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.internet-gateway.id
  }

  tags = {
    Name = "dso-eks-rtb"
  }
}

resource "aws_route_table_association" "route-to-public-subnet" {
  subnet_id = aws_subnet.public-subnet-1.id
  route_table_id = aws_route_table.route-table.id
}

resource "aws_security_group" "security-group-control-plane" {
  name = "dso-eks-controlplane"
  description = "For the control plane"
  vpc_id = aws_vpc.vpc.id

  tags = {
    Name = "dso-eks-controlplane"
  }
}

resource "aws_security_group" "security-group-for-vpc-endpoints" {
  name = "dso-eks-endpoint"
  description = "For VPC endpoints"
  vpc_id = aws_vpc.vpc.id

  tags = {
    Name = "dso-eks-endpoint"
  }
}

resource "aws_vpc_security_group_ingress_rule" "endpoints-rule" {
  security_group_id = aws_security_group.security-group-for-vpc-endpoints.id

  from_port   = 443
  ip_protocol = "tcp"
  to_port     = 443
  referenced_security_group_id = aws_security_group.security-group-for-vpc-endpoints.id
}

resource "aws_vpc_security_group_ingress_rule" "ingress-subnets" {
  security_group_id = aws_security_group.security-group-for-vpc-endpoints.id

  cidr_ipv4   = "10.0.0.0/16"
  from_port   = 0
  ip_protocol = "-1"
  to_port     = 0
}

resource "aws_vpc_endpoint" "ec2-vpc-endpoint" {
  vpc_id = aws_vpc.vpc.id
  service_name = "com.amazonaws.us-east-2.ec2"
  vpc_endpoint_type = "Interface"

  security_group_ids = [
    aws_security_group.security-group-for-vpc-endpoints.id,
  ]

  subnet_ids = [
    aws_subnet.private-subnet-1.id, aws_subnet.private-subnet-2.id, aws_subnet.private-subnet-3.id
  ]

  tags = {
    Name = "EC2-VPCE"
  }
}

resource "aws_vpc_endpoint" "ecr-api-vpc-endpoint" {
  vpc_id = aws_vpc.vpc.id
  service_name = "com.amazonaws.us-east-2.ecr.api"
  vpc_endpoint_type = "Interface"

  security_group_ids = [
    aws_security_group.security-group-for-vpc-endpoints.id,
  ]

  subnet_ids = [
    aws_subnet.private-subnet-1.id, aws_subnet.private-subnet-2.id, aws_subnet.private-subnet-3.id
  ]

  tags = {
    Name = "ECR-API-VPCE"
  }
}

resource "aws_vpc_endpoint" "ecr-dkr-vpc-endpoint" {
  vpc_id = aws_vpc.vpc.id
  service_name = "com.amazonaws.us-east-2.ecr.dkr"
  vpc_endpoint_type = "Interface"

  security_group_ids = [
    aws_security_group.security-group-for-vpc-endpoints.id,
  ]

  subnet_ids = [
    aws_subnet.private-subnet-1.id, aws_subnet.private-subnet-2.id, aws_subnet.private-subnet-3.id
  ]

  tags = {
    Name = "ECR-DKR-VPCE"
  }
}

resource "aws_vpc_endpoint" "s3-gateway-vpc-endpoint" {
  vpc_id = aws_vpc.vpc.id
  service_name = "com.amazonaws.us-east-2.s3"
  vpc_endpoint_type = "Gateway"

  security_group_ids = [
    aws_security_group.security-group-for-vpc-endpoints.id,
  ]

  subnet_ids = [
    aws_subnet.private-subnet-1.id, aws_subnet.private-subnet-2.id, aws_subnet.private-subnet-3.id
  ]

  tags = {
    Name = "S3-GATEWAY-VPCE"
  }
}

resource "aws_vpc_endpoint" "logs-vpc-endpoint" {
  vpc_id = aws_vpc.vpc.id
  service_name = "com.amazonaws.us-east-2.logs"
  vpc_endpoint_type = "Interface"

  security_group_ids = [
    aws_security_group.security-group-for-vpc-endpoints.id,
  ]

  subnet_ids = [
    aws_subnet.private-subnet-1.id, aws_subnet.private-subnet-2.id, aws_subnet.private-subnet-3.id
  ]

  tags = {
    Name = "LOGS-VPCE"
  }
}

resource "aws_vpc_endpoint" "sts-vpc-endpoint" {
  vpc_id = aws_vpc.vpc.id
  service_name = "com.amazonaws.us-east-2.sts"
  vpc_endpoint_type = "Interface"

  security_group_ids = [
    aws_security_group.security-group-for-vpc-endpoints.id,
  ]

  subnet_ids = [
    aws_subnet.private-subnet-1.id, aws_subnet.private-subnet-2.id, aws_subnet.private-subnet-3.id
  ]

  tags = {
    Name = "STS-VPCE"
  }
}

resource "aws_vpc_endpoint" "elb-vpc-endpoint" {
  vpc_id = aws_vpc.vpc.id
  service_name = "com.amazonaws.us-east-2.elasticloadbalancing"
  vpc_endpoint_type = "Interface"

  security_group_ids = [
    aws_security_group.security-group-for-vpc-endpoints.id,
  ]

  subnet_ids = [
    aws_subnet.private-subnet-1.id, aws_subnet.private-subnet-2.id, aws_subnet.private-subnet-3.id
  ]

  tags = {
    Name = "ELB-VPCE"
  }
}

resource "aws_vpc_endpoint" "asg-vpc-endpoint" {
  vpc_id = aws_vpc.vpc.id
  service_name = "com.amazonaws.us-east-2.autoscaling"
  vpc_endpoint_type = "Interface"

  security_group_ids = [
    aws_security_group.security-group-for-vpc-endpoints.id,
  ]

  subnet_ids = [
    aws_subnet.private-subnet-1.id, aws_subnet.private-subnet-2.id, aws_subnet.private-subnet-3.id
  ]

  tags = {
    Name = "ASG-VPCE"
  }
}

resource "aws_vpc_endpoint" "appmesh-env-mgt-vpc-endpoint" {
  vpc_id = aws_vpc.vpc.id
  service_name = "com.amazonaws.us-east-2.appmesh-envoy-management"
  vpc_endpoint_type = "Interface"

  security_group_ids = [
    aws_security_group.security-group-for-vpc-endpoints.id,
  ]

  subnet_ids = [
    aws_subnet.private-subnet-1.id, aws_subnet.private-subnet-2.id, aws_subnet.private-subnet-3.id
  ]

  tags = {
    Name = "APPMESH-ENV-MGT-VPCE"
  }
}

resource "aws_vpc_endpoint" "xray-vpc-endpoint" {
  vpc_id = aws_vpc.vpc.id
  service_name = "com.amazonaws.us-east-2.xray"
  vpc_endpoint_type = "Interface"

  security_group_ids = [
    aws_security_group.security-group-for-vpc-endpoints.id,
  ]

  subnet_ids = [
    aws_subnet.private-subnet-1.id, aws_subnet.private-subnet-2.id, aws_subnet.private-subnet-3.id
  ]

  tags = {
    Name = "XRAY-VPCE"
  }
}

