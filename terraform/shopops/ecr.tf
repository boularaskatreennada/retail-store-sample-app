locals {
  ecr_repositories = [
    "retail-ui",
    "retail-cart",
    "retail-catalog",
    "retail-orders",
    "retail-checkout"
  ]
}

resource "aws_ecr_repository" "retail" {
  for_each = toset(local.ecr_repositories)

  name                 = each.value
  image_tag_mutability = "MUTABLE"
  force_delete         = true

  image_scanning_configuration {
    scan_on_push = true
  }

  tags = {
    Project = "ShopOps"
  }
}
