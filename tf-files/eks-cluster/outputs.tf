output "certificate_authority" {
  value = aws_eks_cluster.eks-cluster.certificate_authority
  description = "Certificate authority of the EKS cluster"
}

output "eks_oidc_url" {
  value = aws_eks_cluster.eks-cluster.identity[0].oidc[0].issuer
}