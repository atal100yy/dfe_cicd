# Install Terraform
brew install terraform  # macOS

# Install Azure CLI
brew install azure-cli

# Login to Azure
az login

# Create Service Principal for Azure DevOps connection
az ad sp create-for-rbac --name "sp-azdo-pipeline" --role Contributor \
  --scopes /subscriptions/YOUR_SUBSCRIPTION_ID

# Create Azure DevOps PAT
# Go to: https://dev.azure.com/your-org/_usersSettings/tokens
# Scopes: Code (Read & Write), Build (Read & Execute), Release (Read, Write, & Execute)

===

# Clone/create directory
mkdir azure-devops-terraform && cd azure-devops-terraform

# Create files structure
mkdir files

# Copy all files above into respective locations

# Set environment variables (alternative to .tfvars)
export TF_VAR_azdo_pat="your-pat"
export TF_VAR_service_principal_key="your-sp-s"

# Initialize Terraform
terraform init

# Plan
terraform plan -var-file=terraform.tfvars

# Apply
terraform apply -var-file=terraform.tfvars -auto-approve

===
verify deployment.

# Get outputs
terraform output

# Visit pipeline URL
# Trigger a build manually or commit a change

===
expected outcomes.

Expected Outcomes
✅ Azure DevOps Project created with Git repo
✅ 3 Python files (xxx.py, yy.py, ccc.py) committed to main branch
✅ YAML pipeline configured with 3 stages (Build → Dev → Test → Prod)
✅ Manual approval gates:

Dev: Auto-deploy (no approval)
Test: 1 approver required
Prod: 2 approvers required + 12-hour timeout
✅ Variable groups for each environment with 
✅ Service connection to Azure subscription
✅ Environments configured with approval checks
====

