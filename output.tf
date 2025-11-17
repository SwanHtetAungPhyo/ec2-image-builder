# AMI Output
output "ami_id" {
  description = "The ID of the created AMI"
  value       = aws_imagebuilder_image_pipeline.pipeline.id
}

# Image Recipe
output "image_recipe_arn" {
  description = "ARN of the Image Builder recipe"
  value       = aws_imagebuilder_image_recipe.recipe.arn
}

# Component
output "component_arn" {
  description = "ARN of the Image Builder component"
  value       = aws_imagebuilder_component.component.arn
}

# Pipeline
output "pipeline_arn" {
  description = "ARN of the Image Builder pipeline"
  value       = aws_imagebuilder_image_pipeline.pipeline.arn
}

output "pipeline_name" {
  description = "Name of the Image Builder pipeline"
  value       = aws_imagebuilder_image_pipeline.pipeline.name
}

# Infrastructure Configuration
output "infrastructure_config_arn" {
  description = "ARN of the infrastructure configuration"
  value       = aws_imagebuilder_infrastructure_configuration.infra_configuration.arn
}

# IAM Role
output "iam_role_arn" {
  description = "ARN of the IAM role for Image Builder"
  value       = aws_iam_role.image_builder_role.arn
}

output "instance_profile_name" {
  description = "Name of the instance profile"
  value       = aws_iam_instance_profile.image_builder_profile.name
}