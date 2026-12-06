
variable "subscription_id" {
  description = "Azure subscription ID"
  type        = string
}

variable "location" {
  description = "Azure deployment region"
  type        = string
  default     = "swedencentral"
}

variable "project_name" {
  description = "Project resource name prefix"
  type        = string
  default     = "pethub"
}

variable "vm_size" {
  description = "Azure virtual machine size"
  type        = string
  default     = "Standard_B2ats_v2"
}

variable "admin_username" {
  description = "Virtual machine administrator"
  type        = string
  default     = "azureuser"
}

variable "ssh_public_key" {
  description = "Administrator SSH public key"
  type        = string
}
