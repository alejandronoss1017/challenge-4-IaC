module "sns_topic" {
  source  = "terraform-aws-modules/sns/aws"
  version = ">= 7.0"

  name = "${var.project_name}-notifications"

  tags = {
    Name = "${var.project_name}-notifications"
  }
}