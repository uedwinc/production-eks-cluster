resource "aws_ecr_repository" "k8s-dashboard" {
  name = "k8s-dashboard"

  image_scanning_configuration {
    scan_on_push = true
  }
}

