output "certificate_authority" {
  value = aws_eks_cluster.eks-cluster.certificate_authority
  description = "Certificate authority of the EKS cluster"
}