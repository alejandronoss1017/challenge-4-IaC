# ECR Public Repository using module
module "ecr" {
  source = "terraform-aws-modules/ecr/aws"
  version = "~> 3.0.0"

  repository_name = var.repository_name
  repository_type = "public"

  public_repository_catalog_data = {
    description = "Public container repository for ${var.project_name}"
  }

  tags = {
    Name = "${var.project_name}-ecr-public"
  }
}

