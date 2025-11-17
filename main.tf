terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "5.99.1"
    }
  }
  cloud {
    organization = "SwanHCP"
    workspaces {
      name = "Prod"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}

# IAM Role for Image Builder
resource "aws_iam_role" "image_builder_role" {
  name = "EC2ImageBuilderRole"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = {
        Service = "ec2.amazonaws.com"
      }
    }]
  })
}

resource "aws_iam_role_policy_attachment" "image_builder_managed" {
  role       = aws_iam_role.image_builder_role.name
  policy_arn = "arn:aws:iam::aws:policy/EC2InstanceProfileForImageBuilder"
}

resource "aws_iam_role_policy_attachment" "ssm_managed" {
  role       = aws_iam_role.image_builder_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_instance_profile" "image_builder_profile" {
  name = "EC2ImageBuilderInstanceProfile"
  role = aws_iam_role.image_builder_role.name
}

resource "aws_imagebuilder_component" "component" {
  name     = "install-docker-caddy"
  platform = "Linux"
  version  = "1.0.0"
  data     = file("image-builder.yaml")
}

# Image Recipe
resource "aws_imagebuilder_image_recipe" "recipe" {
  name         = "docker-caddy-recipe"
  parent_image = "arn:aws:imagebuilder:us-east-1:aws:image/amazon-linux-2023-x86/x.x.x"
  version      = "1.0.0"

  component {
    component_arn = aws_imagebuilder_component.component.arn
  }

  block_device_mapping {
    device_name = "/dev/xvda"

    ebs {
      delete_on_termination = true
      volume_size           = 8
      volume_type           = "gp3"
    }
  }
}

resource "aws_imagebuilder_infrastructure_configuration" "infra_configuration" {
  name                  = "docker-caddy-infra"
  instance_profile_name = aws_iam_instance_profile.image_builder_profile.name
  instance_types        = ["t2.micro"]

  tags = {
    Name = "ImageBuilderInfra"
  }
}

resource "aws_imagebuilder_image_pipeline" "pipeline" {
  name                             = "docker-caddy-pipeline"
  image_recipe_arn                 = aws_imagebuilder_image_recipe.recipe.arn
  infrastructure_configuration_arn = aws_imagebuilder_infrastructure_configuration.infra_configuration.arn

  schedule {
    schedule_expression                = "cron(0 0 * * ? *)"
    pipeline_execution_start_condition = "EXPRESSION_MATCH_AND_DEPENDENCY_UPDATES_AVAILABLE"
  }

  tags = {
    Name = "DockerCaddyPipeline"
  }
}