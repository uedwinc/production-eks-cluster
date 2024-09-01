data "terraform_remote_state" "network" {
  backend = "s3"

  config = {
    bucket = "dso-eks"
    key = "tf-files/eks-cluster/terraform.tfstate"
    region = "us-east-2"
  }
}

data "tls_certificate" "url" {
  url = data.terraform_remote_state.network.outputs.eks_oidc_url
}

resource "aws_iam_openid_connect_provider" "oidc" {
  client_id_list  = ["sts.amazonaws.com"]
  thumbprint_list = [data.tls_certificate.url.certificates[0].sha1_fingerprint]
  url             = data.terraform_remote_state.network.outputs.eks_oidc_url
}