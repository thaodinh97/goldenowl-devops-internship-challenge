mock_provider "aws" {
  mock_data "aws_availability_zones" {
    defaults = { names = ["ap-southeast-1a", "ap-southeast-1b"] }
  }

  mock_resource "aws_lb" {
    defaults = { arn = "arn:aws:elasticloadbalancing:ap-southeast-1:123456789012:loadbalancer/app/test/1" }
  }
  mock_resource "aws_lb_target_group" {
    defaults = { arn = "arn:aws:elasticloadbalancing:ap-southeast-1:123456789012:targetgroup/test/1" }
  }
  mock_resource "aws_iam_role" {
    defaults = { arn = "arn:aws:iam::123456789012:role/test" }
  }
  mock_resource "aws_iam_openid_connect_provider" {
    defaults = { arn = "arn:aws:iam::123456789012:oidc-provider/token.actions.githubusercontent.com" }
  }
  mock_resource "aws_ecr_repository" {
    defaults = { arn = "arn:aws:ecr:ap-southeast-1:123456789012:repository/test" }
  }
  mock_resource "aws_ecs_service" {
    defaults = { arn = "arn:aws:ecs:ap-southeast-1:123456789012:service/test/test" }
  }
}

run "wires_all_modules" {
  command = apply

  assert {
    condition     = startswith(output.app_url, "http://")
    error_message = "app_url must be the ALB URL"
  }

  assert {
    condition     = length(module.network.public_subnet_ids) == 2
    error_message = "ALB needs subnets in 2 AZs"
  }

  assert {
    condition     = module.ecs.cluster_name == "goldenowl-cluster" && module.ecs.service_name == "goldenowl-service"
    error_message = "Names must match env in .github/workflows/cd.yml"
  }
}

run "rejects_single_az" {
  command = plan

  module {
    source = "./modules/network"
  }

  variables {
    name     = "test"
    az_count = 1
  }

  expect_failures = [var.az_count]
}
