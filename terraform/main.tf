# Azure DevOps Project
resource "azuredevops_project" "project" {
  name               = var.project_name
  description        = "Multi-stage Python deployment pipeline with approval gates"
  visibility         = "private"
  version_control    = "Git"
  work_item_template = "Agile"

  features = {
    "repositories" = "enabled"
    "pipelines"    = "enabled"
    "artifacts"    = "enabled"
  }
}

# data "azuredevops_project" "project" {
#   name = "DataPlatform"  # Your existing project name
# }

# Git Repository
resource "azuredevops_git_repository" "repo" {
  project_id = azuredevops_project.project.id
  name       = var.repo_name

  initialization {
    init_type = "Clean"
  }
}

# Upload Python files to repository
resource "azuredevops_git_repository_file" "xxx_py" {
  repository_id       = azuredevops_git_repository.repo.id
  file                = "xxx.py"
  content             = file("${path.module}/files/xxx.py")
  branch              = "refs/heads/main"
  commit_message      = "[Terraform] Add xxx.py"
  overwrite_on_create = true
}

resource "azuredevops_git_repository_file" "yy_py" {
  repository_id       = azuredevops_git_repository.repo.id
  file                = "yy.py"
  content             = file("${path.module}/files/yy.py")
  branch              = "refs/heads/main"
  commit_message      = "[Terraform] Add yy.py"
  overwrite_on_create = true
  depends_on          = [azuredevops_git_repository_file.xxx_py]
}

resource "azuredevops_git_repository_file" "ccc_py" {
  repository_id       = azuredevops_git_repository.repo.id
  file                = "ccc.py"
  content             = file("${path.module}/files/ccc.py")
  branch              = "refs/heads/main"
  commit_message      = "[Terraform] Add ccc.py"
  overwrite_on_create = true
  depends_on          = [azuredevops_git_repository_file.yy_py]
}

# Upload Pipeline YAML
resource "azuredevops_git_repository_file" "pipeline_yaml" {
  repository_id       = azuredevops_git_repository.repo.id
  file                = "azure-pipelines.yml"
  content             = file("${path.module}/files/azure-pipelines.yml")
  branch              = "refs/heads/main"
  commit_message      = "[Terraform] Add Azure Pipeline"
  overwrite_on_create = true
  depends_on          = [azuredevops_git_repository_file.ccc_py]
}

# Service Connection to Azure
resource "azuredevops_serviceendpoint_azurerm" "azure_connection" {
  project_id            = azuredevops_project.project.id
  service_endpoint_name = "Azure-${var.azure_subscription_name}"
  description           = "Managed by Terraform"

  credentials {
    serviceprincipalid  = var.service_principal_id
    serviceprincipalkey = var.service_principal_key
  }

  azurerm_spn_tenantid      = var.tenant_id
  azurerm_subscription_id   = var.azure_subscription_id
  azurerm_subscription_name = var.azure_subscription_name
}

# Variable Groups for Each Environment
resource "azuredevops_variable_group" "dev" {
  project_id   = azuredevops_project.project.id
  name         = "dev-variables"
  description  = "Development environment variables"
  allow_access = true

  variable {
    name  = "ENVIRONMENT"
    value = "dev"
  }

  variable {
    name  = "RESOURCE_GROUP"
    value = "rg-dataplatform-dev"
  }

  variable {
    name  = "AZURE_REGION"
    value = "uksouth"
  }

  variable {
    name      = "DB_PASSWORD"
    secret_value = "dev-secret-123"
    is_secret = true
  }
}

resource "azuredevops_variable_group" "test" {
  project_id   = azuredevops_project.project.id
  name         = "test-variables"
  description  = "Test environment variables"
  allow_access = true

  variable {
    name  = "ENVIRONMENT"
    value = "test"
  }

  variable {
    name  = "RESOURCE_GROUP"
    value = "rg-dataplatform-test"
  }

  variable {
    name  = "AZURE_REGION"
    value = "uksouth"
  }

  variable {
    name      = "DB_PASSWORD"
    secret_value = "test-secret-456"
    is_secret = true
  }
}

resource "azuredevops_variable_group" "prod" {
  project_id   = azuredevops_project.project.id
  name         = "prod-variables"
  description  = "Production environment variables"
  allow_access = true

  variable {
    name  = "ENVIRONMENT"
    value = "prod"
  }

  variable {
    name  = "RESOURCE_GROUP"
    value = "rg-dataplatform-prod"
  }

  variable {
    name  = "AZURE_REGION"
    value = "ukwest"
  }

  variable {
    name      = "DB_PASSWORD"
    secret_value = "prod-secret-789"
    is_secret = true
  }
}

# Environments with Approval Gates
resource "azuredevops_environment" "dev" {
  project_id  = azuredevops_project.project.id
  name        = "Development"
  description = "Development environment - auto-deploy"
}

resource "azuredevops_environment" "test" {
  project_id  = azuredevops_project.project.id
  name        = "Test"
  description = "Test environment - requires approval"
}

resource "azuredevops_environment" "prod" {
  project_id  = azuredevops_project.project.id
  name        = "Production"
  description = "Production environment - requires approval"
}

# ============================================
# LOOKUP USER IDS FROM EMAILS
# ============================================
data "azuredevops_users" "approver_1" {
  principal_name = var.approvers[0]  # First approver
}

# If you have multiple approvers, create multiple data sources
data "azuredevops_users" "approver_2" {
  count          = length(var.approvers) > 1 ? 1 : 0
  principal_name = var.approvers[1]
}


# Third approver (conditional)
data "azuredevops_users" "approver_3" {
  count          = length(var.approvers) > 2 ? 1 : 0
  principal_name = var.approvers[2]
}

# Build the approvers list
# Safe extraction: use one() to get the single user ID or null
locals {
  approver_1_id = try(one(data.azuredevops_users.approver_1.users).id, null)
  approver_2_id = try(one(data.azuredevops_users.approver_2[0].users).id, null)
  approver_3_id = try(one(data.azuredevops_users.approver_3[0].users).id, null)

  # Final clean list of non-null IDs
  approver_ids = compact([
    local.approver_1_id,
    local.approver_2_id,
    local.approver_3_id
  ])
}


# Approval Checks for Test Environment
resource "azuredevops_check_approval" "test_approval" {
  project_id           = azuredevops_project.project.id
  target_resource_id   = azuredevops_environment.test.id
  target_resource_type = "environment"

  timeout = 43200 # 12 hours

  #approvers = var.approvers
  approvers = local.approver_ids

  instructions = <<-EOT
    Please review the deployment to Test environment:
    - Check dev deployment logs
    - Verify application functionality
    - Approve if all checks pass
  EOT
}

# Approval Checks for Production Environment
resource "azuredevops_check_approval" "prod_approval" {
  project_id           = azuredevops_project.project.id
  target_resource_id   = azuredevops_environment.prod.id
  target_resource_type = "environment"

  timeout = 43200 # 12 hours

  # Add multiple approvers for production
  #approvers = var.approvers
  # Use user IDs instead of emails

  approvers = local.approver_ids

  instructions = <<-EOT
    PRODUCTION DEPLOYMENT APPROVAL REQUIRED:
    - Review test environment results
    - Verify all tests passed
    - Confirm change ticket approved
    - Check deployment window
    
    NOTE: Multiple approvals required - check Azure DevOps environment settings
  EOT
}

# Build Pipeline
resource "azuredevops_build_definition" "pipeline" {
  project_id = azuredevops_project.project.id
  name       = "CI-CD-Pipeline"
  path       = "\\Pipelines"

  ci_trigger {
    use_yaml = true
  }

  repository {
    repo_type   = "TfsGit"
    repo_id     = azuredevops_git_repository.repo.id
    branch_name = azuredevops_git_repository.repo.default_branch
    yml_path    = "azure-pipelines.yml"
  }

  variable_groups = [
    azuredevops_variable_group.dev.id,
    azuredevops_variable_group.test.id,
    azuredevops_variable_group.prod.id
  ]

  depends_on = [
    azuredevops_git_repository_file.pipeline_yaml,
    azuredevops_serviceendpoint_azurerm.azure_connection
  ]
}