//IAM Role Setup for Control Plane
//--------------------------------

# Policy document that allows EKS to assume the IAM role
data "aws_iam_policy_document" "cluster-assume-role" {
  statement {
    effect = "Allow"
    actions = ["sts:AssumeRole"]
    principals {
      type = "Service"
      identifiers = ["eks.amazonaws.com"]
    }
  }
}

# Create an IAM role for the control plane
resource "aws_iam_role" "control-plane-role" {
  name = "dso-eks-cluster-role"
  assume_role_policy = data.aws_iam_policy_document.cluster-assume-role.json
}

# Attach the permissions the IAM role needs
resource "aws_iam_role_policy_attachment" "AmazonEKSClusterPolicy" {
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSClusterPolicy"
  role = aws_iam_role.control-plane-role.name
}

//IAM Role Setup for Worker node
//------------------------------

# Policy document that allows EC2 instances to assume the IAM role
data "aws_iam_policy_document" "node-assume-role" {
  statement {
    effect = "Allow"
    actions = ["sts:AssumeRole"]
    principals {
      type = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }
  }
}

# Create an IAM role for the worker node
resource "aws_iam_role" "worker-node-role" {
  name = "dso-eks-node-role"
  assume_role_policy = data.aws_iam_policy_document.node-assume-role.json
}

# Attach the permissions the worker node needs
resource "aws_iam_role_policy_attachment" "AmazonEKSWorkerNodePolicy" {
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSWorkerNodePolicy"
  role = aws_iam_role.worker-node-role.name
}

resource "aws_iam_role_policy_attachment" "AmazonEC2ContainerRegistryReadOnly" {
  policy_arn = "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly"
  role = aws_iam_role.worker-node-role.name
}

resource "aws_iam_role_policy_attachment" "AmazonEKS_CNI_Policy" {
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKS_CNI_Policy"
  role = aws_iam_role.worker-node-role.name
}

//Dependency
//----------

data "terraform_remote_state" "network" {
  backend = "s3"

  config = {
    bucket = "dso-eks"
    key = "tf-files/network/terraform.tfstate"
    region = "us-east-2"
  }
}

//Cluster Creation
//----------------

resource "aws_eks_cluster" "eks-cluster" {
  name = "dso-eks-cluster"
  role_arn = aws_iam_role.control-plane-role.arn

  vpc_config {
    subnet_ids = [
      data.terraform_remote_state.network.outputs.subnet_1_id,
      data.terraform_remote_state.network.outputs.subnet_2_id,
      data.terraform_remote_state.network.outputs.subnet_3_id
    ]

    security_group_ids = [data.terraform_remote_state.network.outputs.security_group_id_control]

    endpoint_private_access = true
    endpoint_public_access  = false
  }

  enabled_cluster_log_types = ["api","audit","authenticator","controllerManager","scheduler"]

  # Already defaults to true, so no need adding this
  bootstrap_self_managed_addons = true

  # Ensure that IAM Role permissions are created before and deleted after EKS Cluster handling.
  # Otherwise, EKS will not be able to properly delete EKS managed EC2 infrastructure such as Security Groups.
  depends_on = [aws_iam_role_policy_attachment.AmazonEKSClusterPolicy]
}

//Node Creation
//-------------

resource "aws_eks_node_group" "eks-node" {
  cluster_name = aws_eks_cluster.eks-cluster.name
  node_group_name = "dso-eks-node"
  node_role_arn = aws_iam_role.worker-node-role.arn

  subnet_ids = [
    data.terraform_remote_state.network.outputs.subnet_1_id,
    data.terraform_remote_state.network.outputs.subnet_2_id,
    data.terraform_remote_state.network.outputs.subnet_3_id
  ]

  scaling_config {
    desired_size = 3
    max_size     = 5
    min_size     = 3
  }
  # Instance type defaults to t3.medium

  # Ensure that IAM Role permissions are created before and deleted after EKS Node Group handling.
  # Otherwise, EKS will not be able to properly delete EC2 Instances and Elastic Network Interfaces.
  depends_on = [
    aws_iam_role_policy_attachment.AmazonEKSWorkerNodePolicy,
    aws_iam_role_policy_attachment.AmazonEC2ContainerRegistryReadOnly,
    aws_iam_role_policy_attachment.AmazonEKS_CNI_Policy,
  ]
}