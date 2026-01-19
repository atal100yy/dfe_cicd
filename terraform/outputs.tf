output "project_url" {
  description = "Azure DevOps project URL"
  value       = "${var.azdo_org_url}/${azuredevops_project.project.name}"
}

output "repository_url" {
  description = "Git repository URL"
  value       = azuredevops_git_repository.repo.remote_url
}

output "pipeline_url" {
  description = "Pipeline URL"
  value       = "${var.azdo_org_url}/${azuredevops_project.project.name}/_build?definitionId=${azuredevops_build_definition.pipeline.id}"
}

output "service_connection_id" {
  description = "Azure service connection ID"
  value       = azuredevops_serviceendpoint_azurerm.azure_connection.id
}

output "environment_ids" {
  description = "Environment IDs"
  value = {
    dev  = azuredevops_environment.dev.id
    test = azuredevops_environment.test.id
    prod = azuredevops_environment.prod.id
  }
}