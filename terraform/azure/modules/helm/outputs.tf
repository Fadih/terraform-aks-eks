output "agic_release_name" {
  description = "Name of the AGIC Helm release"
  value       = try(helm_release.agic[0].name, null)
}

