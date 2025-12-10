output "hello_world_release_name" {
  description = "Name of the hello-world Helm release"
  value       = helm_release.hello_world.name
}

output "hello_world_namespace" {
  description = "Namespace of the hello-world Helm release"
  value       = helm_release.hello_world.namespace
}

output "aws_lb_controller_release_name" {
  description = "Name of the AWS Load Balancer Controller Helm release"
  value       = helm_release.aws_load_balancer_controller.name
}

output "aws_lb_controller_namespace" {
  description = "Namespace of the AWS Load Balancer Controller Helm release"
  value       = helm_release.aws_load_balancer_controller.namespace
}

