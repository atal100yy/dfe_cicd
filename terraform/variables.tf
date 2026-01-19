variable "azdo_org_url" {
  description = "Azure DevOps organization URL"
  type        = string
  default     = "https://dev.azure.com/here2x"
}

variable "azdo_pat" {
  description = "Azure DevOps Personal Access Token"
  type        = string
  sensitive   = true
}

variable "project_name" {
  description = "Azure DevOps project name"
  type        = string
  default     = "DataPlatform-X"
}

variable "repo_name" {
  description = "Git repository name"
  type        = string
  default     = "python-app"
}

variable "azure_subscription_id" {
  description = "Azure subscription ID for service connection"
  type        = string
}

variable "azure_subscription_name" {
  description = "Azure subscription name"
  type        = string
  default     = "Production"
}

variable "service_principal_id" {
  description = "Service Principal (App) ID for Azure connection"
  type        = string
}

variable "service_principal_key" {
  description = "Service Principal secret"
  type        = string
  sensitive   = true
}

variable "tenant_id" {
  description = "Azure AD Tenant ID"
  type        = string
}

variable "approvers" {
  description = "List of approver email addresses"
  type        = list(string)
  default     = []
  
  validation {
    condition     = length(var.approvers) >= 2
    error_message = "At least 2 approvers required for production deployments"
  }
}