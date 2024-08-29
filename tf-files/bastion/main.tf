provider "aws" {
  region = "us-east-2"
}

data "aws_ami" "ubuntu" {
  most_recent = true

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }

  owners = ["099720109477"] # Canonical
}

data "terraform_remote_state" "network" {
  backend = "s3"

  config = {
    bucket = "dso-eks"
    key = "tf-files/network/terraform.tfstate"
    region = "us-east-2"
  }
}

resource "aws_security_group" "allow-ssh-group" {
  name = "dso-eks-bastionSG"
  description = "Allow SSH access for bastion server"
  vpc_id = data.terraform_remote_state.network.outputs.vpc_id

  tags = {
    Name = "dso-eks-bastionSG"
  }

  # This will let terraform create the default all-trafic outbound rule
  # https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/security_group#basic-usage
  egress {
    from_port        = 0
    to_port          = 0
    protocol         = "-1"
    cidr_blocks      = ["0.0.0.0/0"]
    ipv6_cidr_blocks = ["::/0"]
  }
}

resource "aws_vpc_security_group_ingress_rule" "allow_ssh-rule" {
  security_group_id = aws_security_group.allow-ssh-group.id
  cidr_ipv4         = ["MY-IP/16"]
  from_port         = 22
  ip_protocol       = "tcp"
  to_port           = 22
}

resource "aws_instance" "bastion" {
  ami           = data.aws_ami.ubuntu.id
  instance_type = "t2.micro"

  subnet_id = aws_subnet.public-subnet-1.id

  associate_public_ip_address = true

  vpc_security_group_ids = [aws_security_group.allow-ssh.id]

  # This key pair was created on the console
  key_name = "dso-eks-servkey"

  root_block_device {
    volume_size           = 15
    volume_type           = "gp2"
    encrypted             = true
  }

  tags = {
    Name = "dso-eks-bastion"
  }
}