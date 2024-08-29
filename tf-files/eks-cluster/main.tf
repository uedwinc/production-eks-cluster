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

